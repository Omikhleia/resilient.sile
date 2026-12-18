--- A PDF layers package for re·sil·ient.
--
-- @license MIT
-- @copyright (c) 2026 Omikhleia / Didier Willis
-- @module packages.resilient.layers

--- The "resilient.layers" package.
--
-- Extends SILE's `packages.base`.
--
-- @type packages.resilient.layers

local base = require("packages.base")
local package = pl.class(base)
package._name = "resilient.layers"

local pdf -- Loaded later only if needed

--- (Constructor) Initialize the package.
-- @tparam table options Package options
function package:_init (options)
  base._init(self, options)
  if SILE.outputter._name ~= "libtexpdf" then
    SU.debug("resilient.layers", "The resilient.layers package only does something with the libtexpdf backend.")
    self._hasLayersSupport = false
  else
    pdf = require("justenoughlibtexpdf")
    if not pdf.add_page_resource then
      SU.debug("resilient.layers", "The resilient.layers package requires a recent version of SILE.")
      self._hasLayersSupport = false
    else
      self._hasLayersSupport = true
      SU.debug("resilient.layers", "PDF outputter supports layers, package enabled.")
    end
  end
  self._layers = pl.Map()

  local this = self
  SILE.outputter:registerHook("prefinish", function ()
    -- Use a closure to access 'this', check support and release PDF objects.
    if this._hasLayersSupport then
      this:_releasePdfObjects()
    end
  end)
end

--- (Private) Release PDF objects that were kept until the end.
--
-- Layer dictionaries need to be released after the PDF is finished:
--
function package:_releasePdfObjects()
  SU.debug("resilient.layers", "Releasing", self._layers:len(), "PDF layer dictionaries")
  for _, entry in self._layers:iter() do
    pdf.release(entry.dict)
  end

  -- CODE SMELL
  -- We don't expect the method to be called multiple times,
  -- but with SILE's plain class (i.e. not in resilient, which cancels "multiple" package re-loads),
  -- this is possible... So we clear our list of objects to release, just in case.
  self._layers = pl.Map()
end

-- NOTE ON RULES FOR LAYERS DEPENDING ON PDF/A VERSIONS
--
-- PDF/A-1 forbids layers (Optional Content Groups):
--   - Any OCGs must be flattened.
--     --> We are not going to do that for now.
-- PDF/A-2 and PDF/A-3 allow layers (Optional Content Groups) as long as they
-- follow Clause 6.1.12 of ISO 19005-2:
--   - Unique non-empty user-facing names (no hard point here)
--   - Deterministic default state:
--      - The default configuration dictionary (D) must explicitly define visibility
--         (BaseState set to ON or OFF, never Unchanged).
--      - All alternate configuration dictionaries (Configs) are forbidden
--        (i.e. only one canonical initial view)
--   - No dynamic toggling:
--        - Automatic visibility changes based on zoom level, print vs. view state,
--          user language, or page visibility are prohibited.
--        - This forbids using /Usage and /AS auto-state entries.

--- (Private) Create a new PDF layer dictionary if it doesn't exist.
--
-- @tparam string name Name of the layer
-- @treturn table Layer entry containing the PDF dictionary and ID
function package:_createLayer (name)
  if self._layers[name] == nil then
    self._layerCounter = self._layerCounter and (self._layerCounter + 1) or 1
    local id = "resilient_layer_" .. self._layerCounter
    SU.debug("resilient.layers", "Creating layer", id, name)

    -- <<
    --  /Type /OCG                        % Optional Content Group
    --  /Name <...>                       % User-visible name (UTF-16BE hex encoded)
    --  /Usage <<                         % NOT USED: see note above
    --    /Print << /PrintState /OFF >>
    --    /View << /ViewState /ON >>
    --  >>
    -- >>
    --
    local layerSpec = string.format([[<<
      /Type /OCG
      /Name <%s>
    >>]], SU.utf8_to_utf16be_hexencoded(name))
    local layerDict = pdf.parse(layerSpec)

    -- Insert the layer dictionary into the /OCProperties /OCGs array
    local catalog = pdf.get_dictionary("Catalog")
    local ocprops = pdf.lookup_dictionary(catalog, "OCProperties")
    if not ocprops then
      SU.debug("resilient.layers", "Creating /OCProperties in PDF Catalog")

      -- /OCProperties <<
      --   /OCGs [ REFS ]       % Array of references to Optional Content Groups
      --   /D <<                % Default viewing properties
      --     /BaseState /OFF    % Initial visibility state: /ON or /OFF
      --                        % ... or also /Unchanged, in relation to /Configs
      --                        %     but not used in this implementation,
      --                        %     see PDF compatibility note above.
      --     /Order [ REFS ]    % Array defining the order
      --                        % Optional in the PDF specification
      --                        % ... but used by viewers to list the layers in the order they
      --                        %     should also be listed.
      --                        %     Omitting a layer is actually a way to have "technical"
      --                        %     layers which visibility cannot be toggled by the user,
      --                        %     though it seems to depend on the viewers...
      --     /ON [ REFS ]       % Array of OCGs initially turned on
      --                        % ... Only used if needed, esp. when BaseState is /OFF
      --     /OFF [ REFS ]      % Array of OCGs initially turned off
      --                        % ... Only used if needed, esp. when BaseState is /ON
      --     /AS [              % Automatic States (also related to /Usage)
      --                        % ... Not used and not detailed here,
      --                        %     see PDF compatibility note above.
      --        << /Event /Print /OCGs [ REFS ] /Category [ /Print ] >>
      --        << /Event /View  /OCGs [ REFS ] /Category [ /View ] >>
      --     ]
      --   >>
      -- >>
      ocprops = pdf.parse([[<<
        /OCGs []
        /D <<
            /BaseState /OFF
            /Order []
          >>
        >>]])
      pdf.add_dict(catalog, pdf.parse("/OCProperties"), ocprops)
    end
    local ocgs = pdf.lookup_dictionary(ocprops, "OCGs")
    pdf.push_array(ocgs, pdf.reference(layerDict))
    local d = pdf.lookup_dictionary(ocprops, "D")
    local order = pdf.lookup_dictionary(d, "Order")
    pdf.push_array(order, pdf.reference(layerDict))

    self._layers[name] = {
      dict = layerDict,
      id   = id
    }
  end
  return self._layers[name]
end

--- (Override) Register all commands provided by this package.
--
-- Currently provides "layer".
--
function package:registerCommands ()
  self:registerCommand("layer", function (options, content)
    if not self._hasLayersSupport then
      SU.warn("The resilient.layers package requires the libtexpdf outputter to create PDF layers.")
      SILE.process(content)
      return
    end
    local name = SU.required(options, "name", "The 'name' option is required for the layer command.")
    if name == "" then
      SU.error("The 'name' option for the layer command cannot be empty.")
    end

    -- FIXME:
    -- Layers must be declared as page-level resources.
    -- So if the content spans multiple pages, the layer must be referenced in
    -- each page's resources.
    -- Using an (horizontal) liner is overkill: each line is wrapped individually.
    -- But this ensures for now that if a line ends up on a different page, the layer
    -- is correctly registered for that page.
    -- Ideally, we'd need some sort of vertical liner that wraps content by page
    -- (i.e. under the responsibility of the page builder, not the typesetter).
    SILE.typesetter:liner("resilient:layers:layer", content,
      function (box, typesetter, line)
        local ref = self:_createLayer(name)
        local layerDict = ref.dict
        local layerId = ref.id

        local resources = pdf.get_page_resources()
        local props = pdf.lookup_dictionary(resources, "Properties")
        local hasId = props and pdf.lookup_dictionary(props, layerId)
        if not hasId then
          SU.debug("resilient.layers", "Adding layer to currentpage resources:", layerId, name)
          pdf.add_page_resource("Properties", layerId, pdf.reference(layerDict))
        end

        -- Wrap the content between BDC and EMC operators to associate it with the layer.
        pdf.add_content("/OC /" .. layerId .. " BDC\n")
        box:outputContent(typesetter, line)
        pdf.add_content("EMC\n")
      end
    )
  end)
end

package.documentation = [[\begin{document}
The experimental \autodoc:package{resilient.layers} package allows the creation of layers (also known as Optional Content Groups) in a PDF document, which can be used to manage the visibility of content.

\medskip
The command \autodoc:command{\layer[name=<name>]{<content>}} creates a new layer with the specified name and associates the enclosed content with that layer.
The visibility of the content within a layer can be controlled through the PDF viewer’s layer management interface.
\layer[name=Layer example]{This sentence is in a layer.}

\medskip
Note that layers are only supported with SILE’s \code{libtexpdf} outputter, and are ignored otherwise.

Viewers do not all support layers in the same way, and some may ignore them entirely.

Regarding PDF/A compliance, PDF/A-1 forbids the use of layers (which must be flattened).
PDF/A-2 and PDF/A-3 allow layers, with restrictions on their usage.
This package limits its functionality so as to respect these constraints.

\end{document}]]

return package

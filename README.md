# resilient.sile

[![License](https://img.shields.io/github/license/Omikhleia/resilient.sile?label=License)](LICENSE)
[![Luacheck](https://img.shields.io/github/actions/workflow/status/Omikhleia/resilient.sile/luacheck.yml?branch=main&label=Luacheck&logo=Lua)](https://github.com/Omikhleia/resilient.sile/actions?workflow=Luacheck)
[![Luarocks](https://img.shields.io/luarocks/v/Omikhleia/resilient.sile?label=Luarocks&logo=Lua)](https://luarocks.org/modules/Omikhleia/resilient.sile)
[![Documentation](https://img.shields.io/badge/Docs-GitHub%20Pages-blue)](https://omikhleia.github.io/resilient.sile/)

This collection of classes and packages for the [SILE](https://github.com/sile-typesetter/sile) typesetting system provides advanced classes, packages and tools for streamlining the production of high-quality books and documents.

It offers a wide range of features, including:
- At its core, a challenging and interesting “styling” paradigm, allowing to configure many styling decisions with a consistent and unified approach, abstracting the complexity.
- A “master document” format, for easily combining your content from multiple files into a consistent work.
- A pretty strong “book” class, with:
  - A mind-bogling choice of sound page layouts — old-fashioned or modern,
  - Everything you may expect for such a class: parts, chapters, sections, subsections, subsubsections…
  - Highly configurable table of contents, headers, footers, footnotes and sectioning environments,
  - More book divisions (front matter, main matter, back matter) and subdivisions (appendices)…
  - And other useful features, from cross-references to advanced captioned figure and table environments, and more…
- Native support for Markdown and Djot as input formats:
  - A great parity with Markdown, including many Pandoc-like extensions,
  - Djot support with powerful extensions and nicely integrated capabilities.

Whether you are a seasoned typist or a beginner, the _re·sil·ient_ collection aims at making the process of creating beautiful books as simple as possible, from front cover to back cover, using a lightweight markup language for most of the content, if not all of it.

The collection also includes additional components, such as:
- A lightweight “résumé” class, for you to produce a colorful and yet professional-looking _curriculum vitæ_.
- An “invoice” support module, with:
  - An easy-to-use YAML-based input format,
  - Support for hybrid PDF/XML invoices following the Factur-X/ZUGFeRD EN16931 standard.

## Demonstration

Do you want to see what you can do with this collection?
In addition to the nice “User Guide” documentation (see just below), and some [examples](./examples/README.md) included in this repository, there’s also a whole repository of books and show-cases: [Awesome SILE books](https://github.com/Omikhleia/awesome-sile-books).

## Documentation

A complete PDF version of the documentation (but not necessarily always the latest) should be available [HERE](https://drive.google.com/file/d/1f54qDEGWaN-MFN932x-t0jm3V-5VSHee/view?usp=sharing), or in our [Calaméo bookshelf](https://www.calameo.com/accounts/7349338).

Did we say complete? Well, we lied a bit. For Markdown and Djot input, there is also a dedicated booklet, available [HERE](https://drive.google.com/file/d/19VfSMmfBIZwr43U-W842IkSE349wdgZb/view?usp=sharing) — or, again, in our [Calaméo bookshelf](https://www.calameo.com/accounts/7349338).

For advanced users, developers and contributors, some technical documentation is also [available](https://omikhleia.github.io/resilient.sile/).

## Installation

Refer to the dedicated [README](./guides/README.md).

## See also

This collection imports several modules also provided separately, would you find them useful on their own:

- [Paragraph boxes, framed boxes and tables](https://github.com/Omikhleia/ptable.sile)
- [Cross-references](https://github.com/Omikhleia/labelrefs.sile)
- [Superscripts and subscripts](https://github.com/Omikhleia/textsubsuper.sile)
- [Barcodes](https://github.com/Omikhleia/barcodes.sile) (for ISBNs, etc.)
- [QR codes](https://github.com/Omikhleia/qrcode.sile)
- [Couyards](https://github.com/Omikhleia/couyards.sile) (typographic ornaments)
- [Textual graphics embedders](https://github.com/Omikhleia/embedders.sile) (support for Graphviz, Lilypond, &c)
- [Pie charts](https://github.com/Omikhleia/piecharts.sile) (support for pie charts)
- [Code syntax highlighting](https://github.com/Omikhleia/highlighter.sile)

## Historical note

This collection is the successor of “[Omikhleia’s classes & packages for SILE](https://github.com/Omikhleia/omikhleia-sile-packages)”, fully redesigned for SILE v0.14 or upper, and provided as a separate installable module.

Besides all the changes from SILE v0.12 to v0.14, and its new package and class APIs, the redesign entails many more things, with breaking changes. It can be considered as a v2.x of the former solution.

It therefore comes under a new name (also used as a namespace here and there), **resilient**.
The name is a pun on “SILE” (as, after all, the initial target was always on redoing a book class that would satisfy my requirements), but there is a bit more to it than that, which might become more visible when the collection expands.

Note that while this module was originally designed for SILE v0.14, the collection now requires SILE v0.15.13.

## License

The code in this repository is released under the MIT license, (c) 2021-2026 Omikhleia.

The documentation is under CC-BY-SA 2.0.

The examples (i.e. anythings in the “example” folder) have varying licenses and some are used by courtesy of the authors.
Please check their respective license or ask, in case of doubts, for details and exact licensing terms.

The [templates for some book parts](./templates/README.md) are licensed under CC0 Universal / Public Domain, as well as some convenience [schemas](./schemas/README.md) for interoperability and ease of use.

It should go without saying, but the above licenses apply to the source code and documentation of the program, and not to typeset documents produced with it.
Documents composed using this solution remain subject to the terms and conditions set forth by respective copyright holders, i.e. the copyright holders of the original material (documents and assets)

The outputs of the typesetting process encompass several generated files, besides the final PDF document (or other output format that SILE can produce).
They include converted images, temporary files for indexes and table of contents, etc.
In particular, style definition files are also generated, with a content varying depending on the packages and classes used.
Such generated files are also outside the scope of the source code license, and are not covered by it.

Would you want to credit this collection in your works, you are free to do so, but it is not required in any way.

### Vendored libraries

Modified subsets of the following Lua libraries are distributed alongside this collection, in the `lua-libraries` folder:

 - [lunamark](https://github.com/jgm/lunamark), released under the MIT license, (c) 2009 John MacFarlane, _et al._
 - [djot.lua](https://github.com/jgm/djot.lua), released under the MIT license, (c) 2022 John MacFarlane.
 - tinyyaml.lua, released under the MIT license, (c) 2017 peposso and others.

### Non-affiliation disclaimer

My GitHub profile and email have been scraped by third-party directories to create unauthorized profiles and/or send unsolicited outreach disguised as genuine praise.

It is exhausting and disrespectful to see open-source developers treated as free lead-generation fuel for spammy AI startups.
These include AI Lounge (Ryan Allis) and XERP (Ivan Novikov). I have zero affiliation with these platforms and never consented to having my identity or contributions used to inflate their reach or credibility.

Scraped profiles are not community traction. Public contributions are not endorsements.

An open-source licence grants permissions over my code, not ownership of my identity, endorsement of your company, or permission to manufacture a relationship with me.

Respect developers. Respect licences. Respect consent.

![logo](./logos/resilient-banner.png)

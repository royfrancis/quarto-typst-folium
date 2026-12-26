-- Text size classes for spans, e.g. [text]{.large}. Sizes are relative to the
-- surrounding text and follow a major third scale, matching the site CSS.
local span_sizes = {
  largest = "1.953em",
  larger = "1.563em",
  large = "1.25em",
  small = "0.8em",
  smaller = "0.64em",
  smallest = "0.512em",
}

function Span(el)
  if FORMAT == "typst" then
    for _, class in ipairs(el.classes) do
      local size = span_sizes[class]
      if size then
        return {
          pandoc.RawInline("typst", "#text(size: " .. size .. ")["),
          el,
          pandoc.RawInline("typst", "]")
        }
      end
    end
  end
end

function Code(el)
  if FORMAT == "typst" then
    return {
      pandoc.RawInline("typst", "#inline-code["),
      el,
      pandoc.RawInline("typst", "]")
    }
  end
end

-- Quarto parses metadata as markdown, so a standalone "@handle" mention is
-- read as a pandoc citation and fails compilation when the document has no
-- bibliography (an email such as name@nbis.se is not affected). Reconstitute
-- the literal "@id" text instead. Only metadata is touched, so real
-- citations in the document body are unaffected.
local function neutralize_cites(el)
  return el:walk({
    Cite = function(cite)
      local out = pandoc.List({})
      for i, citation in ipairs(cite.citations) do
        if i > 1 then
          out:insert(pandoc.Str(";"))
          out:insert(pandoc.Space())
        end
        if citation.prefix and #citation.prefix > 0 then
          out:extend(citation.prefix)
          out:insert(pandoc.Space())
        end
        out:insert(pandoc.Str("@" .. citation.id))
        if citation.suffix and #citation.suffix > 0 then
          out:extend(citation.suffix)
        end
      end
      return out
    end
  })
end

local function neutralize_meta(value)
  local t = pandoc.utils.type(value)
  if t == "Inlines" or t == "Blocks" then
    return neutralize_cites(value)
  elseif t == "table" or type(value) == "table" then
    for k, v in pairs(value) do
      value[k] = neutralize_meta(v)
    end
    return value
  else
    return value
  end
end

local function is_map(value)
  return pandoc.utils.type(value) == "table"
end

-- A key without a value (`logo:`, or `folium:` with every line below it
-- commented out) arrives as an empty string. An explicit `""` arrives as empty
-- Inlines, so `class: ""` still leaves the class out.
local function is_blank(value)
  return value == nil or (pandoc.utils.type(value) == "string" and value == "")
end

local function fill_missing(target, defaults)
  if defaults == nil or not is_map(defaults) then
    return target
  end
  if is_blank(target) then
    return defaults
  end
  if not is_map(target) then
    return target
  end
  for key, value in pairs(defaults) do
    if is_blank(target[key]) then
      target[key] = value
    else
      target[key] = fill_missing(target[key], value)
    end
  end
  return target
end

-- `logo: path/to/logo.svg` is accepted as a shorthand for `logo: {path: ...}`.
-- This has to happen before the defaults are filled in: a plain value is not a
-- map, so fill_missing would leave it as it is and the template would then
-- read an empty path. `false` and maps are left alone, and an empty path or
-- `true` stands for the default image.
local function expand_image_shorthand(folium)
  for _, key in ipairs({ "logo", "background" }) do
    local value = folium[key]
    local t = pandoc.utils.type(value)
    if value == true or (t == "Inlines" and #value == 0) then
      folium[key] = nil
    elseif t == "Inlines" or (t == "string" and value ~= "") then
      folium[key] = pandoc.MetaMap({ path = value })
    end
  end
end

-- Emails and keywords are data, but Quarto parses them as markdown with smart
-- typography, which turns `'` into a quotation mark element that is lost when
-- Typst converts the content to a string. They are passed on as Typst string
-- literals instead, with the characters as typed.
local straight_quotes = { ["\u{2018}"] = "'", ["\u{2019}"] = "'", ["\u{201C}"] = '"', ["\u{201D}"] = '"' }
local plain_dashes = { ["\u{2013}"] = "--", ["\u{2014}"] = "---", ["\u{2026}"] = "..." }

local function restore(text, characters)
  for from, to in pairs(characters) do
    text = text:gsub(from, to)
  end
  return text
end

local function typst_literal(text)
  text = text:gsub("\\", "\\\\"):gsub('"', '\\"')
  return pandoc.Inlines({ pandoc.RawInline("typst", '#"' .. text .. '"') })
end

local function literal_keyword(value)
  return typst_literal(restore(pandoc.utils.stringify(value), straight_quotes))
end

-- A value that is not an address, such as a note, is left as it is
local function literal_email(value)
  local text = restore(restore(pandoc.utils.stringify(value), straight_quotes), plain_dashes)
  if text:match("^[^%s@]+@[^%s@]+$") then
    return typst_literal(text)
  end
  return value
end

local function literal_data(meta)
  if pandoc.utils.type(meta.keywords) == "List" then
    meta.keywords = meta.keywords:map(literal_keyword)
  elseif not is_blank(meta.keywords) then
    meta.keywords = literal_keyword(meta.keywords)
  end
  local contributors = is_map(meta.nbis) and meta.nbis.contributors
  if pandoc.utils.type(contributors) == "List" then
    for _, person in ipairs(contributors) do
      if is_map(person) and not is_blank(person.email) then
        person.email = literal_email(person.email)
      end
    end
  end
end

function Meta(meta)
  if FORMAT ~= "typst" then
    return nil
  end
  if not is_map(meta.folium) then
    meta.folium = pandoc.MetaMap({})
  end
  expand_image_shorthand(meta.folium)
  -- `fontsize` is the standard Quarto option and an alias of `folium.font-size`,
  -- which wins when both are set. It has to be copied before the defaults are
  -- filled in, or the extension default would always take its place.
  if not is_blank(meta.fontsize) and is_blank(meta.folium["font-size"]) then
    meta.folium["font-size"] = meta.fontsize
  end
  meta.folium = fill_missing(meta.folium, meta["folium-defaults"])
  meta["folium-defaults"] = nil
  -- The extension supplies a default `section-numbering` pattern, but on its own
  -- that would number headings even with `number-sections: false`.
  if not PANDOC_WRITER_OPTIONS.number_sections then
    meta["section-numbering"] = nil
  end
  meta = neutralize_meta(meta)
  literal_data(meta)
  return meta
end

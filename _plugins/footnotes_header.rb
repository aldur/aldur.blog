# frozen_string_literal: true

module FootnotesHeader
  FOOTNOTES_DIV_RE = %r{<div class="footnotes"(?=[\s>])[^>]*>}
  EXISTING_HEADING_RE = %r{<h[1-6][^>]*>\s*Footnotes\s*</h[1-6]>\s*\z}i

  def self.add_header(document)
    return unless document.content

    site = document.site
    markdown = site.find_converter_instance(Jekyll::Converters::Markdown)
    return unless markdown.matches(document.extname)

    match = FOOTNOTES_DIV_RE.match(document.content)
    return unless match
    return if EXISTING_HEADING_RE.match?(match.pre_match)

    document.content = "#{match.pre_match}<h4 id=\"footnotes\">Footnotes</h4>\n\n#{match[0]}#{match.post_match}"
  end
end

Jekyll::Hooks.register [:pages, :documents], :post_convert do |document|
  FootnotesHeader.add_header(document)
end

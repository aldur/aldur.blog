# frozen_string_literal: true

require "kramdown"
require "kramdown-parser-gfm"

module StrictFootnotes
  class Parser < Kramdown::Parser::GFM
    def parse_footnote_definition
      name = @src[1]
      result = super
      # Require a blank line before body text to prevent truncated footnotes.
      unless @src.eos? || @src.check(/(?:[ \t]*\n| {0,3}\[[^\]\n]+\]:)/) || @src.check(IAL_BLOCK_START)
        warning("Invalid footnote continuation for '#{name}' on line #{@src.current_line_number}")
      end
      result
    end
  end

  def self.check(document)
    site = document.site
    markdown = site.find_converter_instance(Jekyll::Converters::Markdown)
    return unless markdown.matches(document.extname)

    _root, warnings = Parser.parse(document.content, site.config["kramdown"])
    errors = warnings.grep(/\AInvalid footnote continuation /)
    return if errors.empty?

    path = File.expand_path(document.path, site.source)
    offset = File.readlines(path).length - document.content.lines.length
    messages = errors.map do |error|
      line = error[/ on line (\d+)\z/, 1].to_i + offset
      "#{document.relative_path}:#{line}: #{error.sub(/ on line \d+\z/, '')}. " \
        "Use four spaces or a tab for continuation lines. Separate body text with a blank line."
    end
    raise Jekyll::Errors::FatalException, messages.join("\n")
  end
end

Jekyll::Hooks.register [:pages, :documents], :pre_render do |document|
  StrictFootnotes.check(document)
end

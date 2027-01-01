# frozen_string_literal: true

require "jekyll"
require "tmpdir"
require "fileutils"
require_relative "../_plugins/strict_footnotes"
require_relative "../_plugins/footnotes_header"

Dir.mktmpdir("footnotes-") do |root|
  sources = ["_posts/2020-01-01-post.md", "_micros/micro.md", "_guides/guide.md", "pages/page.md"]
  front_matter = "---\ntitle: Example\n---\n\n"
  valid = <<~'MARKDOWN'
    Text[^note] and another[^other].

    [^note]: First line.
        The rest of the footnote.

        Another paragraph with **emphasis**.
    [^other]: Another footnote.
    [link]: https://example.com

    Body text after the footnotes.

    `[^inline]: Example`

    ```markdown
    [^example]: First line.
      An example with incorrect indentation.
    ```

    ~~~markdown
    [^example]: First line.
      Another example with incorrect indentation.
    ~~~

        [^example]: Indented code.
          More code.

    <!--
    [^example]: First line.
      A comment with incorrect indentation.
    -->
  MARKDOWN
  write = lambda do |path, content|
    FileUtils.mkdir_p(File.dirname(File.join(root, path)))
    File.write(File.join(root, path), front_matter + content)
  end
  sources.each { |path| write.call(path, valid) }
  File.write(File.join(root, "example.html"), front_matter + "[^example]: HTML.\n  Not Markdown.\n")
  File.write(File.join(root, "_posts/2020-01-02-hidden.md"),
             "---\npublished: false\n---\n[^hidden]: Hidden.\n  Not rendered.\n")

  config = Jekyll.configuration("source" => root, "destination" => File.join(root, "_site"),
                                "collections" => { "micros" => { "output" => true },
                                                   "guides" => { "output" => true } },
                                "quiet" => true)
  build = -> { Jekyll::Site.new(config).tap(&:process) }
  site = build.call
  sources.each do |path|
    document = (site.pages + site.docs_to_write).find { |item| item.path.end_with?(path) }
    raise "Missing document: #{path}" unless document

    footnote = document.output[/<li id="fn:note">(.*?)<\/li>/m, 1]
    unless footnote&.include?("The rest of the footnote.") && footnote.include?("<strong>emphasis</strong>")
      raise "Incomplete footnote in #{path}"
    end
  end

  sources.each do |path|
    (0..3).each do |indent|
      write.call(path, "Text[^note].\n\n[^note]: First line.\n#{' ' * indent}The rest of the footnote.\n")
      begin
        build.call
      rescue Jekyll::Errors::FatalException => error
        unless error.message.include?("#{path}:8:") && error.message.include?("footnote continuation for 'note'")
          raise "Incorrect diagnostic: #{error.message}"
        end
      else
        raise "Expected a build failure in #{path} with #{indent} continuation spaces"
      ensure
        write.call(path, valid)
      end
    end
  end

  ["Text[^note].\n\n[^note]: A single line.\n",
   "Text[^note].\n\n[^note]:\n\tA footnote with tab indentation.\n",
   "Text[^note].\n\n[^note]: First line.\n    Second line.\n\nBody text.\n",
   "Text[^note].\n\n[^note]: A footnote.\n{: .example}\n\nBody text.\n",
   "> Text[^note].\n>\n> [^note]: First line.\n>     The rest of the footnote.\n"].each do |content|
    write.call(sources.first, content)
    build.call
  end

  find_doc = lambda do |built_site, path|
    (built_site.pages + built_site.docs_to_write).find { |item| item.path.end_with?(path) }
  end

  # Automatically add the footnotes header only when footnotes are rendered.
  write.call(sources.first, "Text[^note].\n\n[^note]: A single line.\n")
  built = build.call
  output = find_doc.call(built, sources.first).output
  unless output.scan(%r{<h4 id="footnotes">Footnotes</h4>}).size == 1 &&
         output.include?("<h4 id=\"footnotes\">Footnotes</h4>\n\n<div class=\"footnotes\"")
    raise "Expected automatic footnotes header in #{sources.first}, got:\n#{output}"
  end

  # Do not add a header when there are no footnotes.
  write.call(sources.first, "Just body text without footnotes.\n")
  built = build.call
  output = find_doc.call(built, sources.first).output
  raise "Unexpected footnotes header without footnotes" if output.include?("Footnotes")

  # Do not add a header when a footnote is defined but never referenced.
  write.call(sources.first, "Body text without references.\n\n[^unused]: Unused footnote.\n")
  built = build.call
  output = find_doc.call(built, sources.first).output
  raise "Unexpected footnotes header for unused footnote" if output.include?("Footnotes")

  # Do not duplicate an existing footnotes header.
  ["#### Footnotes", "## Footnotes"].each do |heading|
    write.call(sources.first, "Text[^note].\n\n#{heading}\n\n[^note]: A single line.\n")
    built = build.call
    output = find_doc.call(built, sources.first).output
    headings = output.scan(%r{<h[1-6][^>]*>\s*Footnotes\s*</h[1-6]>}i)
    raise "Expected single footnotes header for #{heading}, got #{headings.size}" unless headings.size == 1
  end

  # Do not modify non-Markdown documents.
  File.write(File.join(root, "footnotes.html"), "#{front_matter}<div class=\"footnotes\" role=\"doc-endnotes\"></div>\n")
  built = build.call
  html_output = find_doc.call(built, "footnotes.html").output
  raise "Unexpected footnotes header in HTML document" if html_output.include?("Footnotes")
end

puts "Footnote regression checks passed."

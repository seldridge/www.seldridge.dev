function Para(para_elem)
   -- Exit if the the paragraph is not `{{briefs}}`.
   if #para_elem.content == 0 or para_elem.content[1].text ~= "{{briefs}}" then
      return nil
   end

   -- Get all the Markdown briefs under `src/briefs`.
   local handle = io.popen("find src/briefs -type f -name '*.md' | sort -n")
   if not handle then
      return nil
   end

   -- Populate a table of the briefs that we've found.  This strips the
   -- directory and the suffix.
   local files = {}
   for line in handle:lines() do
      if line ~= "" then
         -- Clean prefix and strip extension
         local clean_filename = line:gsub("^src/briefs/", ""):gsub("%.md$", "")
         table.insert(files, clean_filename)
      end
   end
   handle:close()

   -- Exit if no briefs are found.
   if #files == 0 then
      return {}
   end

   -- Create an "[ext]" link for a brief file, where `ext` is the file extension
   -- (e.g. "html" or "pdf").  Returns the link element.
   local function make_link(filename, ext)
      local path = "/briefs/" .. filename .. "." .. ext
      return pandoc.Link({ pandoc.Str(ext) }, path)
   end

   -- Returns a "Briefs" section and a list of all the briefs.  In Markdown, this
   -- looks like:
   --
   --     ### Briefs
   --     - newest-brief [[html](link)] [[pdf](link)]
   --     - ...
   --     - oldest-brief [[html](link)] [[pdf](link)]
   --
   -- where `<title>` is the filename of the brief (without the `.md` suffix),
   -- `[html]` links to the HTML version, and `[pdf]` links to the PDF version.
   local list_items = {}
   for _, filename in ipairs(files) do
      table.insert(list_items, {
         pandoc.Plain({
            pandoc.Str(filename),
            pandoc.Space(),
            pandoc.Str("["),
            make_link(filename, "html"),
            pandoc.Str("]"),
            pandoc.Space(),
            pandoc.Str("["),
            make_link(filename, "pdf"),
            pandoc.Str("]"),
         })
      })
   end
   local section_header = pandoc.Header(3, { pandoc.Str("Briefs") })
   local dynamic_list = pandoc.BulletList(list_items)
   return { section_header, dynamic_list }
end

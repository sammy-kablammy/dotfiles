override_whitespace_settings("spaces", 2)

vim.cmd("inoreabbrev <buffer> hr ---")
-- Could perchance be a snippet instead
vim.keymap.set("ia", "cdb", "```\n```<up>", { desc = "Markdown code block" })

-- hide backticks, asterisks, and probably some others (this depends on treesitter)
vim.o.conceallevel = 0

vim.keymap.set('n', '<leader>ma', 'o[](<c-r>#)<esc>^', { desc = "markdown: link to Alternate file", buffer = true })
vim.keymap.set('n', '<leader>mc', 'I[<esc>A]<esc>jI(<esc>A)<esc>kJx', { desc = "markdown: Create link", buffer = true })
vim.keymap.set('n', '<leader>mn', 'o[[<c-r>#]]<esc>^w', { desc = "markdown: link to Alternate file", buffer = true })

vim.keymap.set("i", "<c-x><enter>", "<enter><c-d>- [ ] ", { desc = "create new checkbox", buffer = true })

-- TODO checkbox <>mx should work in visual mode, check every box in the
-- selection. if all are checked, uncheck all. if some are checked, check all.

if vim.fn.expand("%:t") == "resume.md" then
    vim.keymap.set("n", "<leader><enter>", "<cmd>silent make open<enter>", { buffer = true })
end

InsertMap("a", "**<left>")

-- 'a' option is cool but it messes up lists and basically everything
vim.bo.formatoptions = "trqnj"
vim.b.sam_override_formatoptions = true
---------- experimental formatting stuff
-- make bulleted lists continue. i like having 'c' removed from formatoptions
-- for this to feel good.
-- this is IMPORTANT! 'fb:-' overrides 'b:-'. the 'fb' version will preserve
-- indentation in lists while the 'b' version does not, BUT the 'b' version will
-- auto insert new bullets on new lines.
-- NOTE! these kinda ruin gqip, so probably just don't enable them
-- vim.opt.com:remove("fb:-")
-- vim.opt.com:append("b:-")
-- vim.opt.com:append("b:1.")
----------


-- Since diagnostics don't exist in markdown, might as well use d for date:
local date_regex = [[\a*day \a\a\a \d\d\?, \d\d\d\d]] -- example Tuesday Feb 10, 2026
vim.keymap.set("n", "[d", function() vim.fn.search(date_regex, "b") end, { desc = "previous Date" })
vim.keymap.set("n", "]d", function() vim.fn.search(date_regex) end, { desc = "next Date" })
local monday_regex = [[Monday \a\a\a \d\d\?, \d\d\d\d]]
vim.keymap.set("n", "[D", function() vim.fn.search(monday_regex, "b") end, { desc = "previous monday" })
vim.keymap.set("n", "]D", function() vim.fn.search(monday_regex) end, { desc = "next monday" })



-- TODO split this into its own plugin
-- TODO turn off inside of (especially shell) code blocks, turn on after
-- TODO if when gO is pressed, the current buffer type is quickfix, bypass the
-- vimgrep and instead vimgrep in the previous window
-- TODO remove filename and line number from the quickfix entry (if possible)
local function generate_toc(heading_level, include_horizontal_rule)
  if include_horizontal_rule then
    vim.cmd("vimgrep /^\\(#\\{1," .. heading_level .. "\\} \\)\\|---$/ % | copen | wincmd =")
  else
    vim.cmd("vimgrep /^\\(#\\{1," .. heading_level .. "\\} \\)/ % | copen | wincmd =")
  end
  -- so many escape sequences 💀
end

-- NOTE it seems that vim doesn't use g1 through g6... hmm... (it does use g0
-- and g8 though)

vim.keymap.set('n', 'gO', function() generate_toc(2, true) end, { buffer = true })
vim.keymap.set('n', '1gO', function() generate_toc(1) end, { buffer = true })
vim.keymap.set('n', 'g1', function() generate_toc(1) end, { buffer = true })
vim.keymap.set('n', '2gO', function() generate_toc(2, true) end, { buffer = true })
vim.keymap.set('n', '3gO', function() generate_toc(3, true) end, { buffer = true })
vim.keymap.set('n', '4gO', function() generate_toc(4, true) end, { buffer = true })
vim.keymap.set('n', '5gO', function() generate_toc(5, true) end, { buffer = true })
vim.keymap.set('n', '6gO', function() generate_toc(6, true) end, { buffer = true })



----------------------------------
-- virtual text with the first line of a markdown note, used because i don't
-- title my notes

-- TODO move to linkma. in fact, a handy linkma feature would be a function that
-- simply returns info about all the links in the document. each link could have
-- a type (named vs wiki), info about where it goes (a local file, the web), and
-- line number info.

-- this really could use treesitter but ehhhh i don't feel it
-- you need your title to be of the form [](main/*.md) for title to be inserted
function UpdateNoteTitles()
    local notes_dir = vim.g.sam_notes_path .. "/main/"
    ClearNoteTitles()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    for linenum, line in ipairs(lines) do
        local start_idx, end_idx = string.find(line, [[%d%d%d%d%-%d%d%-%d%d_%d%d%-%d%d%-%d%d%.md]])
        if start_idx then
            local filename = notes_dir .. string.sub(line, start_idx, end_idx)
            local fd = io.open(filename, "r")
            local title = "UNKNOWN NOTE :("
            if fd ~= nil then
                local full_title = fd:read("*l")
                fd:close()
                if full_title ~= nil then
                    title = string.sub(full_title, 3) -- (remove "# ")
                end
            end
            local ns_id = vim.api.nvim_create_namespace("markdown_link_note_title")
            vim.api.nvim_buf_set_extmark(0, ns_id, linenum - 1, end_idx, {
                virt_text = {
                    {
                        "  " .. title .. "  ",
                        "MatchParen",
                    },
                },
                virt_text_pos = "eol",
            })
        end
    end
end
function ClearNoteTitles()
    local ns_id = vim.api.nvim_create_namespace("markdown_link_note_title")
    local all_extmarks = vim.api.nvim_buf_get_extmarks(0, ns_id, 0, -1, {})
    for _, extmark in pairs(all_extmarks) do
        vim.api.nvim_buf_del_extmark(0, ns_id, extmark[1])
    end
end
-- i choose BufWrite because the act of scanning the entire buffer and
-- opening/closing several files could turn out very taxing if done frequently
vim.api.nvim_create_autocmd({ "BufEnter", "BufWrite" }, {
    buffer = 0,
    callback = UpdateNoteTitles,
    desc = "update markdown note titles",
})

-- For any youtube links, show which are not backed up locally.
function UpdateYoutubeDownloadStatus()
    -- TODO don't just search here, also search the corresponding text file
    -- TODO make a stink if the text file is not there or is empty
    -- TODO put all stringy constanty things in actual constants in a central place, or at least at the top of files
    -- TODO youtube handling should exist in its own module
    local video_backups_dir = "/home/sam/kablam/public/ytdlp/"
    ClearYoutubeDownloadStatus()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    for linenum, line in ipairs(lines) do
        -- TODO also support youtu.be links, youtube.com/clip links, etc.
        local start_idx, end_idx = string.find(line, "youtube.com/watch?")
        if start_idx then
            local video_id_start = start_idx + #"youtube.com/watch?v="
            local id_length = 11 -- it appears all IDs are this long
            local video_id = string.sub(line, video_id_start, video_id_start + id_length - 1)
            local files = vim.fs.find(function(name, path)
                return name:match(".*" .. video_id .. ".*")
            end, { path = video_backups_dir, type = "file", })
            local title = "video not downloaded"
            local hlgroup = "Substitute"
            if #files > 0 then
                title = "video downloaded: " .. files[1]
                hlgroup = "TabLine"
            end
            local ns_id = vim.api.nvim_create_namespace("markdown_link_youtube")
            vim.api.nvim_buf_set_extmark(0, ns_id, linenum - 1, end_idx, {
                virt_text = {
                    {
                        "  " .. title .. "  ",
                        hlgroup,
                    },
                },
                virt_text_pos = "eol",
            })
        end
    end
end
function ClearYoutubeDownloadStatus()
    local ns_id = vim.api.nvim_create_namespace("markdown_link_youtube")
    local all_extmarks = vim.api.nvim_buf_get_extmarks(0, ns_id, 0, -1, {})
    for _, extmark in pairs(all_extmarks) do
        vim.api.nvim_buf_del_extmark(0, ns_id, extmark[1])
    end
end
-- i choose BufWrite because the act of scanning the entire buffer and
-- opening/closing several files could turn out very taxing if done frequently
vim.api.nvim_create_autocmd({ "BufEnter", "BufWrite" }, {
    buffer = 0,
    callback = UpdateYoutubeDownloadStatus,
    desc = "update youtube download status",
})



filetype_create_listify_keymaps()



-- experimental list item textobject

-- a list item is defined as a line beginning with whitespace then '-', and
-- ending at the next such line (or a newline) (or EOF)
--
-- ...BUT be careful not to reach too far back. if you ever reach a newline you must stop!

-- function assumes 'inner', can override to 'around'
function select_list_item(is_around)
    local cursor_line, cursor_col = unpack(vim.api.nvim_win_get_cursor(0))

    -- search upward until no longer matches, put marker just before
    local linenum = cursor_line
    local is_list_item_start = vim.fn.match(vim.fn.getline(linenum), [[^\s*- ]]) >= 0
    local is_list_item_body = vim.fn.trim(vim.fn.getline(linenum)) ~= ""
    while not is_list_item_start and is_list_item_body do
        linenum = linenum - 1
        is_list_item_start = vim.fn.match(vim.fn.getline(linenum), [[^\s*- ]]) >= 0
        is_list_item_body = vim.fn.trim(vim.fn.getline(linenum)) ~= ""
    end
    if not is_list_item_start then
        -- The cursor was not actually on a list item to begin with; this is just some random text
        return
    end
    local list_item_start_linenum = linenum
    -- search downward until no longer matches, put marker just before
    linenum = cursor_line
    is_list_item_start = vim.fn.match(vim.fn.getline(linenum + 1), [[^\s*- ]]) >= 0
    is_list_item_body = vim.fn.trim(vim.fn.getline(linenum)) ~= ""
    while not is_list_item_start and is_list_item_body do
        linenum = linenum + 1
        is_list_item_start = vim.fn.match(vim.fn.getline(linenum), [[^\s*- ]]) >= 0
        is_list_item_body = vim.fn.trim(vim.fn.getline(linenum)) ~= ""
    end
    local list_item_end_linenum = math.max(linenum - 1, cursor_line)

    local startcol = vim.fn.match(vim.fn.getline(list_item_start_linenum), "- ") + #"- "
    local endcol = #vim.fn.getline(list_item_end_linenum) - 1
    if is_around then
        startcol = 0
        endcol = 9999999
    end

    vim.api.nvim_buf_set_mark(0, "<", list_item_start_linenum, startcol, {})
    vim.api.nvim_buf_set_mark(0, ">", list_item_end_linenum, endcol, {})
    vim.api.nvim_feedkeys("gv", "n", true)
end
vim.keymap.set("x", "ix", function() select_list_item(false) end)
vim.keymap.set("o", "ix", ":normal vix<cr>")
vim.keymap.set("x", "ax", function() select_list_item(true) end)
vim.keymap.set("o", "ax", ":normal vax<cr>")

-- add to linkma a mapping that converts "[ ]" -> "~[ ]~" as in "this todo is
-- worth keeping because it logs my thoughts at the time, but i'm canceling it"

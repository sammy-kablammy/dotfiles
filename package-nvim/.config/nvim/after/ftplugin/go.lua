-- we love golang!!! hooray!!!

override_whitespace_settings("tabs", 4)

vim.bo.formatprg = "gofmt"

-- integrate vim's :make command and quickfix list with go
vim.cmd("compiler go")
vim.bo.makeprg = "go run"

vim.keymap.set("n", "<leader><enter>", "<cmd>!go run .<cr>", { buffer = true, desc = "run current file" })
vim.keymap.set("n", "<leader>gt", "<cmd>!go test .<cr>", { buffer = true, desc = "go test" })
-- gb is git blame right now
-- vim.keymap.set("n", "<leader>gb", "<cmd>!go test -bench=.<cr>", { buffer = true, desc = "go benchmark" })

vim.cmd([[inoreabbrev ien if err != nil {]])
vim.cmd([[inoreabbrev ienf if err != nil {<cr>log.Fatal(err)<cr>}]])

vim.b.sam_documentation_url = "https://pkg.go.dev/std"

create_filetype_snippets({
    ["f"] = "for i := 0; i < len; i++ {\n    $1\n}",
    ["m"] = "func main() {\n    $1\n}",
    ["p"] = 'fmt.Println("$1")',
    ["a"] = "slice = append(slice, val)\n",
    ["e"] = 'fmt.Fprintf(os.Stderr, "$1\\n")',
})

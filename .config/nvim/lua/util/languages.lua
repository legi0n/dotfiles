local M = {}

local specs = {
    lua = {
        filetypes = { "lua" },
        servers = {
            lua_ls = {
                settings = {
                    Lua = {
                        diagnostics = { globals = { "vim" } },
                        completion = { callSnippet = "Replace" },
                    },
                },
            },
        },
        formatters = { "stylua" },
    },

    python = {
        detect = { "uv", "python3", "python" },
        filetypes = { "python" },
        servers = {
            pyright = {
                before_init = function(params)
                    params.capabilities.textDocument.diagnostic = nil
                end,
                settings = {
                    pyright = {
                        disableOrganizeImports = true,
                    },
                    python = {
                        analysis = {
                            diagnosticSeverityOverrides = {
                                reportUnusedImport = "none",
                                reportUnusedVariable = "none",
                                reportUndefinedVariable = "none",
                                reportDuplicateImport = "none",
                            },
                        },
                    },
                },
            },
            ruff = {},
        },
        formatters = { "ruff_fix", "ruff_format" },
    },

    c = {
        detect = { "clang", "gcc" },
        filetypes = { "c", "cpp" },
        servers = {
            clangd = {},
        },
        formatters = { "clang-format" },
    },

    java = {
        detect = { "javac" },
        filetypes = { "java" },
        servers = {
            jdtls = {},
        },
        formatters = { "google-java-format" },
    },

    typescript = {
        detect = { "tsc", "bun", "deno", "node" },
        filetypes = { "javascript", "typescript" },
        servers = {
            ts_ls = {},
        },
        formatters = { "prettier" },
    },

    web = {
        filetypes = { "json", "jsonc", "yml", "yaml", "markdown", "html", "css" },
        formatters = { "prettier" },
    },
}

local mason_package_aliases = {
    ruff_fix = "ruff",
    ruff_format = "ruff",
}

M.formatter_opts = {
    ["clang-format"] = {
        prepend_args = { "--style", "{IndentWidth: 4, TabWidth: 4, UseTab: Never}" },
    },
    ["google-java-format"] = {
        prepend_args = { "--aosp" },
    },
    ["prettier"] = {
        prepend_args = { "--tab-width", "4", "--use-tabs", "false" },
    },
}

local function has_any_cmd(cmds)
    if not cmds or #cmds == 0 then
        return true
    end
    for _, cmd in ipairs(cmds) do
        if vim.fn.executable(cmd) == 1 then
            return true
        end
    end
    return false
end

local cached_active

local function active_specs()
    if cached_active then
        return cached_active
    end

    local out = {}
    for name, spec in pairs(specs) do
        if has_any_cmd(spec.detect) then
            out[name] = spec
        end
    end

    cached_active = out
    return out
end

function M.servers()
    local servers = {}
    for _, spec in pairs(active_specs()) do
        for name, cfg in pairs(spec.servers or {}) do
            servers[name] = cfg
        end
    end
    return servers
end

function M.tools()
    local seen, tools = {}, {}
    local function add(pkg)
        pkg = mason_package_aliases[pkg] or pkg
        if not seen[pkg] then
            seen[pkg] = true
            tools[#tools + 1] = pkg
        end
    end

    for _, spec in pairs(active_specs()) do
        for _, fmt in ipairs(spec.formatters or {}) do
            add(fmt)
        end
        for _, tool in ipairs(spec.tools or {}) do
            add(tool)
        end
    end

    table.sort(tools)
    return tools
end

function M.formatters_by_ft()
    local out = {}
    for _, spec in pairs(active_specs()) do
        for _, ft in ipairs(spec.filetypes or {}) do
            out[ft] = spec.formatters
        end
    end
    return out
end

return M

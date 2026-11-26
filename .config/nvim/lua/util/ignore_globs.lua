local M = {}

M.globs = {
    -- Version control
    ".git/",

    -- Dependencies & virtual environments
    "node_modules/",
    "vendor/",
    ".venv/",
    "venv/",
    "env/",
    ".uv/",

    -- Build outputs & packaging artifacts
    "build/",
    "dist/",
    "out/",
    "target/",
    "bin/",
    "obj/",
    "coverage/",
    "htmlcov/",
    ".output/",
    ".cache/",
    ".eggs/",
    "*.egg-info/",

    -- Language & tool caches
    "__pycache__/",
    ".ruff_cache/",
    ".pytest_cache/",
    ".mypy_cache/",
    ".tox/",
    ".nox/",
    ".gradle/",
    ".eslintcache",
    ".prettier-cache",

    -- Binary & media files
    "*.{png,jpg,jpeg,gif,webp,ico,icns,bmp,tif,tiff,avif,heic}",
    "*.{pdf,ps,eps}",
    "*.{mp3,mp4,m4a,aac,ogg,flac,wav,wma,opus}",
    "*.{mov,mkv,avi,webm,wmv,mpeg,mpg}",
    "*.{ttf,otf,woff,woff2,eot}",
    "*.{zip,tar,gz,tgz,bz2,xz,7z,rar,zst}",
    "*.{sqlite,sqlite3,db,db3}",
    "*.{o,obj,a,lib,so,dll,dylib,exe,pyd}",
    "*.{pyc,pyo,class,jar,war,ear,wasm}",

    -- Generated & minified files
    "*.min.js",
    "*.min.css",
    "*.map",

    -- Temporary files
    "*.tmp",
    "*.swp",
    "*.swo",
    "*~",
}

local cached_rg_args

function M.rg_args()
    if cached_rg_args then
        return cached_rg_args
    end

    local args = { "--hidden" }
    for _, glob in ipairs(M.globs) do
        args[#args + 1] = "--glob"
        args[#args + 1] = "!" .. glob
    end

    cached_rg_args = args
    return args
end

return M

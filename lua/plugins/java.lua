-- Custom Java/JDTLS configuration for LazyVim
-- Uses Java 25 from SDKMAN instead of the system default (Java 8)

local function get_java_path()
  -- Try Java 25 first, then 21, then fall back to system java
  local java25 = os.getenv("HOME") .. "/.sdkman/candidates/java/25-tem"
  if vim.fn.isdirectory(java25) == 1 then
    return java25
  end

  local java21 = os.getenv("HOME") .. "/.sdkman/candidates/java/21.0.2-tem"
  if vim.fn.isdirectory(java21) == 1 then
    return java21
  end

  -- Fall back to system java (will fail if < 21)
  return nil
end

local java_home = get_java_path()

if not java_home then
  vim.notify("Java: Could not find Java 21+ in SDKMAN", vim.log.levels.ERROR)
  return {}
end

-- Override nvim-jdtls configuration
return {
  -- Disable lspconfig jdtls to avoid using Mason's default wrapper
  {
    "neovim/nvim-lspconfig",
    opts = {
      setup = {
        jdtls = function()
          return true -- prevent lspconfig from starting jdtls
        end,
      },
    },
  },
  -- Configure nvim-jdtls with custom Java path
  {
    "mfussenegger/nvim-jdtls",
    opts = function()
      local root_dir = function(path)
        return vim.fs.root(path, { "pom.xml", "build.gradle", "build.gradle.kts", ".git" })
      end

      local project_name = function(root_dir)
        return root_dir and vim.fs.basename(root_dir)
      end

      local jdtls_config_dir = function(name)
        return vim.fn.stdpath("cache") .. "/jdtls/" .. name .. "/config"
      end

      local jdtls_workspace_dir = function(name)
        return vim.fn.stdpath("cache") .. "/jdtls/" .. name .. "/workspace"
      end

      -- Use Mason's jdtls wrapper with --java-executable argument
      local jdtls_bin = vim.fn.stdpath("data") .. "/mason/bin/jdtls"
      local cmd = { jdtls_bin, "--java-executable=" .. java_home .. "/bin/java" }

      -- full_cmd adds configuration and workspace dirs
      local full_cmd = function(_)
        local fname = vim.api.nvim_buf_get_name(0)
        local root = root_dir(fname)
        local name = project_name(root)
        local full_cmd = vim.deepcopy(cmd)

        if name then
          vim.fn.mkdir(jdtls_config_dir(name), "p")
          vim.fn.mkdir(jdtls_workspace_dir(name), "p")
          vim.list_extend(full_cmd, {
            "-configuration",
            jdtls_config_dir(name),
            "-data",
            jdtls_workspace_dir(name),
          })
        end
        return full_cmd
      end

      return {
        root_dir = root_dir,
        project_name = project_name,
        jdtls_config_dir = jdtls_config_dir,
        jdtls_workspace_dir = jdtls_workspace_dir,
        cmd = cmd,
        full_cmd = full_cmd,
        dap = { hotcodereplace = "auto", config_overrides = {} },
        dap_main = {},
        test = true,
        settings = {
          java = {
            inlayHints = {
              parameterNames = {
                enabled = "all",
              },
            },
          },
        },
      }
    end,
  },
}

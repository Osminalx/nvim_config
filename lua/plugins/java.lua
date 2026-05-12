-- jdtls (Java Language Server) necesita Java 17+ para ejecutarse,
-- aunque puede analizar y compilar proyectos Java 8 sin problema.
-- Forzamos Java 25 Temurin desde SDKMAN para que jdtls arranque.
return {
  "mfussenegger/nvim-jdtls",
  init = function()
    -- Buscar Java 17+ en SDKMAN dinámicamente (no hardcodear versión)
    local handle = io.popen('ls -d ~/.sdkman/candidates/java/*tem* 2>/dev/null | grep -E "[0-9]{2,}" | sort -V | tail -1')
    if handle then
      local java_home = handle:read("*l")
      handle:close()
      if java_home then
        vim.env.JAVA_HOME = java_home:gsub("^%s*(.-)%s*$", "%1")
      end
    end
  end,
}

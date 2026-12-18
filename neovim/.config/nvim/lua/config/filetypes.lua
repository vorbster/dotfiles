-- Ansible files use filetype yaml.ansible. Plain YAML stays yaml.
-- LSP matches the full filetype, so yamlls and ansiblels never share a buffer.
--
-- vim.filetype.add anchors each pattern with ^ and $, so these patterns must
-- not include those anchors themselves.
--
-- A directory named inventory/ is not enough. This infra tree keeps plain YAML
-- there. Ansible projects look like ~/baseconfig: roles/<name>/tasks, or they
-- carry ansible.cfg / .ansible-lint.

local ansible_dirs = {
  "/group_vars/",
  "/host_vars/",
  "/playbooks/",
  "/molecule/",
  "/inventory/",
  "/inventories/",
}

local role_parts = {
  "tasks",
  "handlers",
  "defaults",
  "vars",
  "meta",
}

local module_patterns = {
  "ansible%.[%w_]+%.[%w_]+",
  "community%.[%w_]+%.[%w_]+",
  "amazon%.aws%.[%w_]+",
  "kubernetes%.core%.[%w_]+",
  "azure%.azcollection%.[%w_]+",
  "google%.cloud%.[%w_]+",
  "containers%.podman%.[%w_]+",
  "cisco%.[%w_]+%.[%w_]+",
  "netapp%.[%w_]+%.[%w_]+",
  "dellemc%.[%w_]+%.[%w_]+",
  "fortinet%.[%w_]+%.[%w_]+",
  "f5networks%.[%w_]+%.[%w_]+",
  "hetzner%.hcloud%.[%w_]+",
  "theforeman%.foreman%.[%w_]+",
  "awx%.awx%.[%w_]+",
  "openstack%.cloud%.[%w_]+",
  "junipernetworks%.[%w_]+%.[%w_]+",
}

local cfn_tags = {
  "Ref",
  "GetAtt",
  "Sub",
  "FindInMap",
  "Join",
  "Select",
  "Split",
  "GetAZs",
  "ImportValue",
  "If",
  "And",
  "Or",
  "Not",
  "Equals",
  "Base64",
  "Cidr",
  "Condition",
  "Transform",
  "ForEach",
  "Length",
  "ToJsonString",
}

---@param lines string[]
---@param pattern string
---@return boolean
local function has(lines, pattern)
  for _, line in ipairs(lines) do
    if line:find(pattern) then
      return true
    end
  end
  return false
end

---@param lines string[]
---@return boolean
local function has_cfn_tag(lines)
  for _, tag in ipairs(cfn_tags) do
    if has(lines, "!" .. tag .. "$") or has(lines, "!" .. tag .. "[%s'\"{[]") then
      return true
    end
  end
  return false
end

--- YAML that must stay on the YAML language server.
---@param lines string[]
---@return boolean
local function is_other_yaml(lines)
  if has(lines, "^%s*AWSTemplateFormatVersion%s*:") then
    return true
  end
  if has(lines, "^%s*Resources%s*:") and (has(lines, "Type:%s*AWS::") or has(lines, "Type:%s*['\"]AWS::")) then
    return true
  end
  if has_cfn_tag(lines) then
    return true
  end
  if has(lines, "^%s*apiVersion%s*:") and has(lines, "^%s*kind%s*:") then
    return true
  end
  if
    has(lines, "^apiVersion%s*:")
    and has(lines, "^name%s*:")
    and has(lines, "^version%s*:")
    and not has(lines, "^kind%s*:")
  then
    return true
  end
  if has(lines, "^on%s*:") or has(lines, "^['\"]on['\"]%s*:") then
    if has(lines, "^jobs%s*:") or has(lines, "^%s*runs%-on%s*:") then
      return true
    end
  end
  if has(lines, "^%s*jobs%s*:") and has(lines, "^%s*runs%-on%s*:") then
    return true
  end
  if has(lines, "^%s*services%s*:") and (has(lines, "^%s*image%s*:") or has(lines, "^%s*build%s*:")) then
    return true
  end
  if has(lines, "^stages%s*:") and has(lines, "^%s*script%s*:") then
    return true
  end
  return false
end

---@param path string
---@return boolean
local function is_other_yaml_path(path)
  local normalized = path:gsub("\\", "/")
  local tail = normalized:match("([^/]+)$") or ""
  if
    tail == "docker-compose.yml"
    or tail == "docker-compose.yaml"
    or tail == "compose.yml"
    or tail == "compose.yaml"
    or tail == "Chart.yaml"
    or tail == "Chart.yml"
    or tail == ".gitlab-ci.yml"
    or tail == "kustomization.yml"
    or tail == "kustomization.yaml"
  then
    return true
  end
  if tail:find("^compose%.") or tail:find("^docker%-compose%.") then
    return true
  end
  if normalized:find("/.github/workflows/", 1, true) then
    return true
  end
  local parent = vim.fs.dirname(normalized)
  if vim.uv.fs_stat(parent .. "/Chart.yaml") or vim.uv.fs_stat(vim.fs.dirname(parent) .. "/Chart.yaml") then
    return true
  end
  return false
end

---@param lines string[]
---@return boolean
local function looks_like_ansible(lines)
  for _, pattern in ipairs(module_patterns) do
    if has(lines, pattern) then
      return true
    end
  end
  if has(lines, "^%$ANSIBLE_VAULT") or has(lines, "!vault[%s|]") then
    return true
  end
  if
    has(lines, "^%s*import_playbook%s*:")
    or has(lines, "^%s*import_tasks%s*:")
    or has(lines, "^%s*include_tasks%s*:")
    or has(lines, "^%s*import_role%s*:")
    or has(lines, "^%s*include_role%s*:")
    or has(lines, "^%s*include_vars%s*:")
    or has(lines, "^%s*gather_facts%s*:")
    or has(lines, "^%s*vars_files%s*:")
    or has(lines, "^%s*pre_tasks%s*:")
    or has(lines, "^%s*post_tasks%s*:")
  then
    return true
  end
  if
    has(lines, "ansible_host%s*:")
    or has(lines, "ansible_user%s*:")
    or has(lines, "ansible_port%s*:")
    or has(lines, "ansible_connection%s*:")
    or has(lines, "ansible_become[%w_]*:")
  then
    return true
  end

  local hosts = has(lines, "^%s*hosts%s*:") or has(lines, "^%s*%-%s*hosts%s*:")
  if
    hosts
    and (
      has(lines, "^%s*tasks%s*:")
      or has(lines, "^%s*roles%s*:")
      or has(lines, "^%s*%-%s*name%s*:")
      or has(lines, "^%s*become%s*:")
      or has(lines, "^%s*handlers%s*:")
    )
  then
    return true
  end
  if has(lines, "^tasks%s*:") and has(lines, "^%s*%-%s*name%s*:") then
    return true
  end
  if (has(lines, "^collections%s*:") or has(lines, "^roles%s*:")) and has(lines, "^%s*%-%s*name%s*:") then
    return true
  end
  if has(lines, "^%s*children%s*:") and has(lines, "^%s*hosts%s*:") then
    return true
  end
  if has(lines, "^all%s*:") and (has(lines, "^%s*hosts%s*:") or has(lines, "^%s*children%s*:")) then
    return true
  end
  return false
end

--- Role collections such as ~/baseconfig often have no ansible.cfg.
--- A bare roles/ directory is not a project. Plain YAML often lives there.
---@param path string
---@return boolean
local function in_ansible_project(path)
  local dir = vim.fs.dirname(path)
  if vim.fs.root(dir, { "ansible.cfg", ".ansible-lint" }) then
    return true
  end
  for _ = 1, 12 do
    local roles = dir .. "/roles"
    local roles_stat = vim.uv.fs_stat(roles)
    if roles_stat and roles_stat.type == "directory" then
      local handle = vim.uv.fs_scandir(roles)
      if handle then
        while true do
          local name, typ = vim.uv.fs_scandir_next(handle)
          if not name then
            break
          end
          if typ == "directory" then
            local tasks = vim.uv.fs_stat(roles .. "/" .. name .. "/tasks")
            if tasks and tasks.type == "directory" then
              return true
            end
          end
        end
      end
    end
    local parent = vim.fs.dirname(dir)
    if parent == dir then
      break
    end
    dir = parent
  end
  return false
end

---@param path string
---@return boolean
local function strong_ansible_path(path)
  local normalized = path:gsub("\\", "/")
  -- Role files stay Ansible even when the repo has no ansible.cfg.
  for _, part in ipairs(role_parts) do
    if normalized:find("/roles/[^/]+/" .. part .. "/") then
      return true
    end
    if normalized:find("/" .. part .. "/main%.yml$") or normalized:find("/" .. part .. "/main%.yaml$") then
      return true
    end
  end
  if not in_ansible_project(normalized) then
    return false
  end
  for _, dir in ipairs(ansible_dirs) do
    if normalized:find(dir, 1, true) then
      return true
    end
  end
  return false
end

---@param path string
---@param bufnr integer
---@return string?
local function ansible_filetype(path, bufnr)
  if not (path:find("%.yml$") or path:find("%.yaml$")) then
    return nil
  end
  if not bufnr or bufnr < 0 or not vim.api.nvim_buf_is_valid(bufnr) then
    return nil
  end

  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, 200, false)
  -- Playbook content wins when a file embeds a manifest or a template.
  if looks_like_ansible(lines) then
    return "yaml.ansible"
  end
  if is_other_yaml(lines) or is_other_yaml_path(path) then
    return nil
  end
  if strong_ansible_path(path) then
    return "yaml.ansible"
  end
  return nil
end

vim.filetype.add({
  extension = {
    -- Registers the name so :checkhealth vim.lsp accepts ansiblels.
    ["yaml.ansible"] = "yaml.ansible",
  },
  pattern = {
    [".*%.yml"] = { ansible_filetype, { priority = 10 } },
    [".*%.yaml"] = { ansible_filetype, { priority = 10 } },
  },
})

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        yamlls = {
          settings = {
            yaml = {
              -- CloudFormation short forms (!Ref, !GetAtt, !Sub, ...).
              -- https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/intrinsic-function-reference.html
              -- "scalar"/"sequence"/"mapping" is the YAML shape. The type after ":" is
              -- what the function evaluates to, so schema checks accept the tag.
              customTags = {
                "!And sequence:boolean",
                "!Base64 mapping:string",
                "!Base64 scalar:string",
                "!Cidr sequence:array",
                "!Condition scalar:boolean",
                "!Equals sequence:boolean",
                "!FindInMap sequence:string",
                "!GetAtt scalar:string",
                "!GetAtt sequence:string",
                "!GetAZs scalar:array",
                "!If sequence:string",
                "!ImportValue mapping:string",
                "!ImportValue scalar:string",
                "!Join sequence:string",
                "!Length sequence:integer",
                "!Not sequence:boolean",
                "!Or sequence:boolean",
                "!Ref scalar:string",
                "!Select sequence:string",
                "!Split sequence:array",
                "!Sub scalar:string",
                "!Sub sequence:string",
                "!ToJsonString mapping:string",
                "!ToJsonString sequence:string",
                "!Transform mapping",
              },
            },
          },
        },
      },
    },
  },
}

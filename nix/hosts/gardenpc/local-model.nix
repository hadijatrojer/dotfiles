{
  lib,
  pkgs,
  pkgs-unstable,
  ...
}:

let
  model = {
    id = "ornith-1.5-9b";
    name = "Ornith 1.5 9B (gardenpc)";
    contextWindow = 8192;
    maxTokens = 2048;
    # Set to a compatible drafter GGUF to enable speculative decoding.
    draftFile = null;
    draftType = "draft-simple";
  };
  port = 11435;
  weights = pkgs.fetchurl {
    url = "https://huggingface.co/ornith-ai/Ornith-1.5-9B-GGUF/resolve/abdd624b12ebf020b767fff532ff44fe552b28c3/Ornith-1.5-9B-Q4_K_M.gguf";
    sha256 = "70c112196e0b7023803c9762752e46d29e612a92c83f995bc3ba1ceb07e8fab6";
  };
  baseUrl = "http://127.0.0.1:${toString port}/v1";
  discovery = pkgs.writeText "llama-swap.ts" ''
    const baseUrl = ${builtins.toJSON baseUrl};

    async function discover({ signal } = {}) {
      const timeout = AbortSignal.timeout(2000);
      const response = await fetch(baseUrl + "/models", {
        signal: signal ? AbortSignal.any([signal, timeout]) : timeout,
      });
      if (!response.ok) {
        throw new Error("llama-swap model catalog returned HTTP " + response.status);
      }

      const { data } = await response.json();
      return data.flatMap(({ id, name, meta }) => {
        const model = meta?.llamaswap;
        if (!Number.isSafeInteger(model?.contextWindow) || model.contextWindow <= 0 ||
            !Number.isSafeInteger(model.maxTokens) || model.maxTokens <= 0 ||
            typeof id !== "string" || !id) {
          return [];
        }

        return [{
          id,
          name: typeof name === "string" && name ? name : id,
          contextWindow: model.contextWindow,
          maxTokens: model.maxTokens,
          reasoning: model.reasoning === true,
          input: model.input?.includes("image") ? ["text", "image"] : ["text"],
          compat: { supportsUsageInStreaming: true },
          cost: { input: 0, output: 0, cacheRead: 0, cacheWrite: 0 },
        }];
      });
    }

    export default async function (pi) {
      // Pi resolves explicit CLI model selections before the first refresh.
      const models = await discover().catch(() => []);
      pi.registerProvider("llama-swap", {
        baseUrl,
        apiKey: "llama-swap",
        api: "openai-completions",
        models,
        refreshModels: discover,
      });
    }
  '';
  configurePi = pkgs.writeShellApplication {
    name = "pi-local-model";
    runtimeInputs = [
      pkgs.jq
      pkgs.coreutils
      pkgs.diffutils
    ];
    text = ''
      umask 077
      agent_dir="''${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}"
      mkdir -p "$agent_dir/extensions"
      ln -sfnT ${discovery} "$agent_dir/extensions/llama-swap.ts"

      target="$agent_dir/models.json"
      if [[ ! -f "$target" ]]; then
        exit 0
      fi
      temporary="$(mktemp "$agent_dir/.pi-local-model.XXXXXX")"
      trap 'rm -f "$temporary"' EXIT
      # shellcheck disable=SC2016
      jq --arg url ${lib.escapeShellArg baseUrl} '
        if .providers["llama-swap"] | (.baseUrl == $url and .apiKey == "llama-swap") then
          .providers["llama-swap"] |= del(.baseUrl, .apiKey, .api, .models)
          | if .providers["llama-swap"] == {} then del(.providers["llama-swap"]) else . end
        else . end
      ' "$target" > "$temporary"
      if ! cmp -s "$temporary" "$target"; then
        mv -fT "$temporary" "$target"
      fi
    '';
  };
in
{
  services.llama-swap = {
    enable = true;
    listenAddress = "127.0.0.1";
    inherit port;
    settings = {
      healthCheckTimeout = 180;
      models.${model.id} = {
        inherit (model) name;
        ttl = 300;
        metadata = {
          inherit (model) contextWindow maxTokens;
          reasoning = true;
          input = [ "text" ];
        };
        cmd = lib.concatStringsSep " " (
          [
            "${pkgs-unstable.llama-cpp-vulkan}/bin/llama-server"
            "--host 127.0.0.1 --port ${"$"}{PORT}"
            "--model ${weights} --alias ${model.id}"
            "--ctx-size ${toString model.contextWindow} --parallel 1 --jinja"
            "--load-mode mmap --fit on --fit-target 1024"
            "--temp 0.6 --top-p 0.95"
          ]
          ++ lib.optionals (model.draftFile != null) [
            "--spec-type ${lib.escapeShellArg model.draftType}"
            "--spec-draft-model ${lib.escapeShellArg (toString model.draftFile)}"
          ]
        );
      };
    };
  };

  systemd.services.llama-swap.serviceConfig = {
    PrivateUsers = lib.mkForce false;
    MemoryDenyWriteExecute = lib.mkForce false;
    SupplementaryGroups = [
      "render"
      "video"
    ];
  };

  systemd.user.services.pi-local-model = {
    description = "Configure llama-swap model discovery in Pi";
    wantedBy = [ "default.target" ];
    restartTriggers = [ configurePi ];
    unitConfig.ConditionUser = "hadijatrojer";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = lib.getExe configurePi;
    };
  };
}

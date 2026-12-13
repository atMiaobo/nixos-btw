{ pkgs, inputs, ... }:

let
  unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};

  remotePaths = [
    "/home/mihao/mnt/hddrive/**"
    "/home/mihao/remotehdd/**"
  ];

  remoteNoop = map (path: {
    url = path;
    run = "noop";
  }) remotePaths;

in
{
  programs.yazi = {
    enable = true;

    package = unstable.yazi;
    
    #Other bullshit to fix slow remote folder laoding
    plugins = {
      mime-ext = unstable.yaziPlugins.mime-ext;
    };

    settings = {
      mgr = {
        # Newest files first, directories first
        sort_by = "mtime";
        sort_reverse = true;
        sort_dir_first = true;

        # Display file sizes
        linemode = "size";
      };

      plugin = {
        prepend_preloaders = remoteNoop;

        # Allow on-demand previews
        prepend_previewers = [];

        # Fast extension-based MIME detection on remote HDD
        prepend_fetchers = [
          {
            url = "*/";
            run = "mime.dir";
            group = "mime";
            prio = "high";
          }
        ] ++ map (path: {
          url = path;
          run = "mime-ext.local";
          group = "mime";
          prio = "high";
        }) remotePaths;
      };
    };

    initLua = ''
      -- Avoid reading remote file contents for MIME detection
      require("mime-ext.local"):setup {
        fallback_file1 = false,
      }

      -- Show selected file count
      Status:children_add(function(self)
        local count = #self._tab.selected
        return string.format(" %d selected ", count)
      end, 500, Status.RIGHT)
    '';
  };

  # shortcuts

}

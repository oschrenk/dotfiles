# gallery-dl — download media from Instagram and other sites.
{ pkgs, ... }:
{
  programs.gallery-dl = {
    enable = true;
    settings.extractor = {
      base-directory = "~/Downloads";
      instagram = {
        directory = [ "Instagram" ];
        filename = "{username}_{date:%Y-%m-%d}_{post_shortcode}_{num}.{extension}";
        postprocessors = [
          {
            name = "metadata";
            event = "post";
            mode = "custom";
            content-format = "{description}\n";
            filename = "{username}_{date:%Y-%m-%d}_{post_shortcode}.txt";
          }
          {
            name = "exec";
            event = "after";
            filter = "extension == 'mp4'";
            commands = [
              [
                "${pkgs.ffmpeg}/bin/ffmpeg"
                "-nostdin"
                "-loglevel"
                "error"
                "-n"
                "-i"
                "{_path}"
                "-map"
                "0"
                "-c"
                "copy"
                "{_path:[:-4]}.mkv"
              ]
              [
                "rm"
                "{_path}"
              ]
            ];
          }
        ];
      };
    };
  };
}

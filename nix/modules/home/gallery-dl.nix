# gallery-dl — download media from Instagram and other sites.
_:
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
        ];
      };
    };
  };
}

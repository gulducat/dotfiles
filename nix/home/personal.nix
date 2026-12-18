{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # work laptop already comes with these
    libreoffice
    slack

    calibre-no-speech # base calibre has a huge japanese tts lib...

    qbittorrent
  ];

  # need to manually install rpm on fedora @ work for 1password integration
  programs.vivaldi = {
    enable = true;
    commandLineArgs = [
      "--disable-features=AutofillSavePaymentMethods"
    ];
    extensions = [
      { id = "aeblfdkhhhdcdjpifhhbdiojplfjncoa"; } # 1password
      { id = "eimadpbcbfnmbkopoojfekhnkhdbieeh"; } # dark reader
      { id = "ddkjiahejlhfcafbddmgiahcphecmpfh"; } # ublock origin lite
      { id = "ldgfbffkinooeloadekpmfoklnobpien"; } # raindrop.io bookmarks
    ];
  };


}

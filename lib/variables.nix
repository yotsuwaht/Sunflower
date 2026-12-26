{
  user = {
    username = "yobber";
    name = "yobberbyte";
    gitUser = "yotsuwaht";
    email = "jacobadvincula021@gmail.com";
  };

  system = {
    hostname = "yobber-nix";
    timezone = "Asia/Manila";
    locale = "en_US.UTF-8";
  };

  hardware = {
    nvidia = {
      enable = true;
      intelBusId = "PCI:0@0:2:0";
      nvidiaBusId = "PCI:1@0:0:0";
    };
  };
}

{ pkgs, ... }:

{
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  powerManagement.enable = false;
  zramSwap.enable = true;


}

{ pkgs }:

let
  inherit (pkgs) kdePackages;
  nativeBuildInputs = [
    pkgs.cmake
    pkgs.ninja
    pkgs.gettext
    kdePackages.extra-cmake-modules
    kdePackages.wrapQtAppsHook
  ];
in
{
  # 锁定的 signond 没有 OAuth2 插件。使用 KIO 自带的浏览器登录和密钥环后端。
  kio-gdrive = kdePackages.kio-gdrive.overrideAttrs (old: {
    buildInputs = old.buildInputs ++ [ kdePackages.qtkeychain ];
    cmakeFlags = (old.cmakeFlags or [ ]) ++ [ "-DCMAKE_DISABLE_FIND_PACKAGE_KAccounts6=ON" ];
  });

  kregexpeditor = pkgs.stdenv.mkDerivation {
    pname = "kregexpeditor";
    version = "unstable-2026-12-06";
    src = pkgs.fetchFromGitHub {
      owner = "KDE";
      repo = "kregexpeditor";
      rev = "23cffe17b1c60c86f515e0a94790b75cb452843f";
      hash = "sha256-0RzIkecpFVInQLNUEkF2hoNWyAh1S7leyW4P/aYaEAM=";
    };
    nativeBuildInputs = nativeBuildInputs ++ [
      pkgs.bison
      pkgs.flex
      kdePackages.kdoctools
    ];
    buildInputs = with kdePackages; [
      qtbase
      ki18n
      ktextwidgets
      kcoreaddons
      kconfigwidgets
      kwidgetsaddons
      kcrash
      kxmlgui
    ];
  };

  hash-o-matic = pkgs.stdenv.mkDerivation (finalAttrs: {
    pname = "hash-o-matic";
    version = "1.0.1";
    src = pkgs.fetchurl {
      url = "mirror://kde/stable/hash-o-matic/hash-o-matic-${finalAttrs.version}.tar.xz";
      hash = "sha256-v6vcEiNPmuc7plLYgdZukiD7o/i79gdPzeag6QzH/Bo=";
    };
    inherit nativeBuildInputs;
    buildInputs = with kdePackages; [
      qtbase
      qtdeclarative
      qtsvg
      kirigami
      kirigami-addons
      ki18n
      kcoreaddons
      kconfig
      kdbusaddons
      kwindowsystem
      libkleo
      qgpgme
      pkgs.gpgmepp
    ];
  });
}

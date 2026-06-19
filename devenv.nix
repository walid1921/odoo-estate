{ pkgs, lib, config, inputs, ... }:

{
  # https://devenv.sh/basics/
  env.ODOO_RC = "odoo.conf";

  # https://devenv.sh/packages/
  packages = [
    pkgs.ruff
  ];

  # https://devenv.sh/languages/
  languages.python = {
    enable = true;
    version = "3.13";
    venv.enable = true;
    venv.requirements = ./requirements.txt;
  };

  # https://devenv.sh/processes/
  processes = {
    odoo.exec = "./odoo-bin";
  };

  # https://devenv.sh/services/
  # services.postgres.enable = true;

  # https://devenv.sh/scripts/
  scripts.update.exec = "./odoo-bin -u $1 --stop-after-init";

  # https://devenv.sh/git-hooks/
  # git-hooks.hooks = {
  #   ruff.enable = true;
  #   ruff-format.enable = true;
  # };

  # See full reference at https://devenv.sh/reference/options/
}

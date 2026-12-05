# SPDX-FileCopyrightText: 2025 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{ config, ... }:
let
  trusted_ssh_keys = [
    # change this to your ssh key
    "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAvHVpmZsJWy5QzK7Hy7ZooY7Ac5eyubUdDhHP2RObrVZ8WiqOeMpw1yu5gq7FqSr4NlUcKpZ+m1OnfuuPQPDY5KgKH9643dfPout4mXr1mL4zFEJ9X+tFoiZBkXxuCSzai0nlxrODYk9W9uTe+MhcSxXIfV6RhOKqoqPK1Nt1SHpdBpuhARlmMtUNiPr0F8zhvPx9L8/A0nJwQ+miXdGrIkzTkcuFzgVO4YJ6Wopjeov5yq2uFBnz/BQ9wlOCetlONsAB890NWZT4uANl4bt/dkUmP5plweil41C+her8LuVvOszycrAg1GYcmX4mE+euTF+eDswJ/peapb9dWLBKg28qkzY7sGdvahXKzK2Vsi9qGfZ29l85IO5tXKfGdjnDPlFA6JKe4iv8Bi4qPvPV+ohNZ/WoqU04UDRchFaiwooXi3OQwlknhQWwqktTj0lYWrm003iHmLMfB93NEmlrvi/5tBVIiyEDHiIpEfz5wDeJ6QwvnWnpSG8wAji2BVsgNH43AzcaAdrvh0A8ldHkv0EctfLv4rI1IyHg1wEpgYpRctwti4x7+JW18FUJp+8ouIg8wAm3nlHNjuq0OtZJMu1PrWihPJPPxewMOAcKGVuJ0+ylu0dPK53hpniZfr5h/qASHhGk9VHgvUNkSEQYjTg8IRpaKnkGreexWId4UPx4VVw1ObY5724FI4KtYg7s2T5ZHOB6ulCmZ0GglbHIeClATeUtSMLRn+2HXLESegbBmfAFtRi4gfsSKnOpzDQLw6bO03ErBshP9l9/NUkm85mrjURMPXn8LnpX6EwIYXJhgcJYLZ7hPd83M+0Oa+FFaDnLvuuV7MvCzvqKREzmBHwlQJr79nyGuYL2D1nRbHZrcLfc92ANpHgtPt9dO2IJRAJDXvwnzTa3WZdI1XlIh9lYYDaajRcmOJil0XHGxjHUqAk2qXEccTQIfhzlZ+95H2Lwa0ME4tAHZP0khSlaUEhtyNBIFUPYxSPKUUFNe7LYxgnzfLdw39tRuM7qcnKz74TKiDg2OBWHIME6wxm9grIBBN5vjVgUN1ZqtJopD1tXW1/9kZKuPqc5HgYMQojxFO8+QxNcD+G2WR6iEC2N/7AmRqAWoHX+4hacQ4qd1F620sq2Xe+3If4jOB+fVcOYQ2p4bw57r8Hc2/z5kqJQPN5f/cxQS4ZQk2zaYDNFspLk2M4WgZux3/bXb+mYQprqL94DV9q/3QWKiVBnJdT9eSBoGkNi9fhNq1G4weWd3PdmT8C3ul0vc9nsgdwJnFD9Mm0P4ys/13b8BUWjxMFA3Io+KTzr/PgvIosLN3z2Ww50xLTtnwjH9aH+K7KvAwokexNAqbYaj5StqWRj+vOjm358lO48rTMBY8CFJq9R2BR22WhUyzMM/pYUF0+EhK+MLKxHtRBr5GT/K290F1kHxfoLOF3KuTOdcd05N3WuvSsfaRidCnXWa7uwAk9rAhSRbU4tVwlhZZyDrfhBShwVRs1lVSLQZrWK/yPrkn8/aACzCndan/WpaYBlKyjMFZrZT8gSUl5IuKhosphdtJTF/qPDZoTfG39Xo9X5kKQhGtbz95FAvoFXXRNUNoAFDcNH2BptWlrfJJwiLJwWYiYEtmazFAlU93tCoQ3izR3qt8UhnF/vy3zB/XrYV3VX8QB/kleoAyIbvi/OHrOsWkk92la1dn84Qqwih5YRNbD0gR0vMnNQmbr/lGCBYSTcbD7fJjUOM/wm8CMfgpOUz8WftrM6x4IJ/MmjIaSxGb7Ech2XwDOI3Vcovxcj4H2T96nW ssmvabaa@disko-elysium"
    "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVA8O2gcfp+sqD/AP9BJypxHw8YdC4N38K0Dbb7W+HPiuEF2Tx/PObv5TBcXPo4D6HJijHHn2MlgBloawXMVmP717I9bl6TWqhygSQGSUUljXTZ/pEXRBcuZ+vtEptC2LcbdcNfKVB/tOPTNTDpVHt8HvWU+nvAnpCoEiFKNA4L/s2kntTK0xk2gu71YofAntZ9yZMRegrualVQyRaywVzotzK0+MEBBw/0AZ6I/4XpEDZt+bwMxX0hjoQbXEoUPv53mlsJJ4A9Uqp+fZVfJA8LZGKM2KW2V/BI6o4itRP5ujzRgUfIn+owUDFBsCRQii+CIpkIfBD57ihJwU+5INYe2cUCDLsJLqnvLticnZprlT8YRZxwPrj0Ix3B5QZ5Yh7jr4ViCK0Ve/GFpIxz5MESelBE6VJQSbZGgini3QWXN27Ek+lGLG8NJUoP/ikLywRpMdHxJzBAFWWE9VjxSesWi4KV6BvtdvuMrOGEDG/0zTvL8GfRzYcvWSQ8fapGkSdO8G5peUGShXgpiVT2imEFLfw9rFdxYRnqbMaDoYzc7DnPCaGVmW4EYSYXd2CyfN0antCpn+FKOM7mUVmNDIPL7pZ7S9uIl42l4IPgT9CVHt3jMSBRFThnVfE3V0SD7aOwg9UspHBmDNbx2yuJA8/UFZgga3zvuEBc3gDmR0Bki6skH5xuMjYCffeB9bqQCfqJlr0oenXrrjvY2XW9W1xrcpT23jpQOkSt8ksmubYR7am+DAyEGf76bcxX3ckQWkNlsvq+vMNtOjvDIImM10uSDN8NVku7KbwAe9+1gINSY9mGwNpj+nTixl6d+NToKoxkd4hCbYEDz27kMePiAC+8Ze0k9WbYc5Ywfg6uOFFL3vnhKJm97ueKQ1LNA2MQQMtbPjlSbo21+A0oSXb7wGa/kOjEffARpdWB4Pj83/Ax5lX5cZysq6XEoId8gHNa45X1UFwQ36Ve1AVcMl9408myU1Z0jFqNkQEXx9owRDo4VDb0qQtx+Gy+qpey1fqMWJhdTzE4zhvcqB0nJBRo02qrjN8BNDmp9XyHT83Nv4sX6DyHpcylstrKF4+tdX6Xk+Vi5jL4DEUZWug4O3uLWM5onU/flBBxG4tscsBPAruuP/Bk4CEWS2jANqvgtGzk0tIvgAgR5JdYv9A7s18tFcKECGBrs5w53s4THTaOEcJ5ZDMoiQq3nS7x0J+mU0wT6UUOBGYwEmF8vnQwZhUYoHUHB4CaJh/SrAD3Ex1l55VZyrNthHPQBFpwR1if/g21EI9K8XjPvTS5QPi4/NgJKgKXftoAZtuzQCKgAbQiX88Ox++1upcukI1guG3MuCdilUIrcl85xg3uyj4Wg03YGgirw7pHL4XkL6WI3BqzkQ1Hgah1/RcZSVIkQt01ld34hjQaQ/7RvTIbbcudumHXzp33n85k/OMBjIXyyfvThnWI7zPznRMo6QqrqIKI7tkK39GMVCpRoEdnv2OjCzA/6nWTvFLn62J3At58ijd94T7yTmJrMTQFKHOez9gWh1fMJrQ5iMmWkoIvky2iaPe7yhf7KbWMTvQugERgKjbmml5rnui2K77pUYAvwzG2QuMU6pL5pNJpMI+QS3McJtvxhh46Yogo6y8VgdbSz4AUhqmP5eHsAnBWi4TaRrVbv7ZfrHr2psunD3H7QLbyBs7KH/Fl+js+Jtjrc7JYA+cAxZtI5CSA9j35G2wkNWSIIy/nH7l0wC0bG9bYUIVh5hG9IsnQR5welhfNqmvPgR/eAUiAkJXa152pK5IzoneCRBd+VQni ssmvabaa@tjmaxxer"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBDcnwk3vUJDAzD4m28LZHUBju3Fb7J613R7FW4RtR4t ssmvabaa@msi-colgate"
  ];
  inherit (config.meta) username;
  secureSSH = _: {
    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
        AllowUsers = [
          username
          "sandbox"
          "forgejo"
        ];
      };
    };
    services.fail2ban.enable = true;
  };

in
{
  flake.modules.nixos = {
    pc =
      { pkgs, ... }:
      {
        imports = [ secureSSH ];
        users.users.${username}.openssh.authorizedKeys.keys = trusted_ssh_keys;
        services.avahi.extraServiceFiles.ssh = "${pkgs.avahi}/etc/avahi/services/ssh.service";
      };
    vps = {
      imports = [ secureSSH ];
    };
    homelab = {
      imports = [ secureSSH ];
    };
    iso =
      { pkgs, ... }:
      {
        systemd.services.sshd.wantedBy = pkgs.lib.mkForce [ "multi-user.target" ];
        users.users.root.openssh.authorizedKeys.keys = trusted_ssh_keys;

      };
  };
}

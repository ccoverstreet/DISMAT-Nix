# DISMAT Nix 

This is a collection of nix expressions for various applications we use. Currently each application has its own repo as well with their own flake definitions. This one is a self-contained version that hosts all individual applications. I am still undecided if I should integrate everything into this repo. The benefit of the monorepo approach is that I can update the flake inputs for all applications at the same time.

## Usage

- Adding this repo as a flake input provides a default package that will install all applications. Each application can be individually installed/run by referencing their provided packages (ex. to run one `nix run github:ccoverstreet/DISMAT-Nix#RMCProfile`).
- A quick way to install all applications is to add this flake to your nix profile.
  - `nix profile add github:ccoverstreet/DISMAT-Nix`
  - This will add all applications to your nix profile and PATH

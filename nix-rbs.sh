#!/bin/sh

# Rebuild from this checkout; nixos-rebuild picks the configuration matching the hostname
sudo nixos-rebuild switch --flake .

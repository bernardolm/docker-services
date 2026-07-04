#!/usr/bin/env /bin/zsh

pihole --allow-regex '(\.|^)ads\.google\.com$'
pihole --allow-regex '(\.|^)google-analytics\.com$'
pihole --allow-regex '(\.|^)googleapis\.com$'
pihole --allow-regex '(\.|^)googletagmanager\.com$'
pihole --allow-regex '(\.|^)live\.com$'
pihole --allow-regex '(\.|^)microsoft\.com$'

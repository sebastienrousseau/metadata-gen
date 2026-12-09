# SPDX-FileCopyrightText: 2024 - 2026 metadata-gen contributors
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Renders .github/demo.gif with VHS (https://github.com/charmbracelet/vhs).
# Run `make demo`, which builds the examples first so no compile output
# is recorded. Every command shown is one of the crate's own examples.
# The README serves the WebP conversion from cloudcdn.pro
# (metadata-gen/v1/images/demo.webp).

Output .github/demo.gif

Set Shell "bash"
Set FontSize 15
Set Width 1200
Set Height 600
Set Padding 20
Set Theme "Catppuccin Mocha"
Set TypingSpeed 35ms

Hide
Type "export PS1='$ ' && clear"
Enter
Show

Type "cargo run -q --example required_fields_example"
Enter
Sleep 3s

Type "cargo run -q --example schema_org_example"
Enter
Sleep 4s

Type "cargo run -q --example streaming_example"
Enter
Sleep 4s

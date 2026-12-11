# Regenerate with: vhs docs/demo/demo.tape   (run from the repository root)
Output docs/demo/demo.gif
Set Shell "bash"
Set FontSize 18
Set Width 1100
Set Height 600
Set Padding 24
Set TypingSpeed 45ms
Set Theme "Catppuccin Mocha"

Hide
Type "source docs/demo/setup.sh && clear" Enter
Sleep 500ms
Show

Type "pub doctor" Sleep 400ms Enter
Sleep 3s
Type "cd my-repo && pub reports/q4-latency.html" Sleep 400ms Enter
Sleep 2.5s
Type "# Someone removes my-docs.pages.dev from the Access app..." Sleep 300ms Enter
Hide
Type "demo_unlock" Enter
Show
Type "pub reports/q4-latency.html" Sleep 400ms Enter
Sleep 3.5s
Hide
Type "demo_relock" Enter
Show
Type "pub mv my-repo/reports/q4-latency.html my-repo/archive/q4-latency.html" Sleep 400ms Enter
Sleep 2s
Type "cat ~/pub/_redirects   # old links keep working" Sleep 400ms Enter
Sleep 3s

# Settings for the machine named LDN-5CG4450GCN (work laptop).
# Loaded by bashrc.sh after bashrc.d/, when hostname matches the file name.

#════════════════════════════  SSH Agent and Keys - Begin  ════════════════════════════

baz_ssh_agent ~/.ssh/bazGithub

#════════════════════════════  Work Laptop  ════════════════════════════

# I've put terraform in C:\Users\bazzazp\AppData\Local\Microsoft\WindowsApps
# because that was already part of the PATH
# alias tf="/c/Users/bazzazp/proj/terraform.exe"
# alias tf="terraform"

#════════════════════════════  Navigate  ════════════════════════════

# cd $proj  # Terminal instances inside VSCode will also navigate which breaks your debugging

baz_echo "Adding claude pairwork scripts to PATH"
path_append "$HOME/projbaz/workplace/claude-wd/coding"

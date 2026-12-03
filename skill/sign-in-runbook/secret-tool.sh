#!/usr/bin/env bash
# sign-in-runbook helper. Two jobs, and neither ever prints a secret.
#   secret-tool.sh take  <dest-file> <required-prefix|none> [min-length]   hidden prompt -> dest (mode 600)
#   secret-tool.sh check <file> [required-prefix|none] [min-length]        mode, size, prefix yes/no, length ok/not
# "take": you paste at a hidden prompt (never on screen, in chat or in shell history). It refuses a value that doesn't
#   start with the prefix or is too short, refuses an existing file or link at the destination, writes to a fresh
#   private temp file first, and creates the destination folder with mode 700 if it doesn't exist yet. An existing
#   folder's permissions are never changed; check reports them.
# "check": compares the prefix and length inside the shell; the output never contains the file's text. (Like any
#   check, someone running it many times with guesses could learn a secret's start: it's a convenience, not a vault.)
# Run "take" yourself in a normal terminal window: a prompt run through Claude's own command tool has no keyboard.
set -u
cmd=${1:-}; f=${2:-}; pre=${3:-}; min=${4:-20}
[[ -n $cmd && -n $f ]] || { echo "usage: secret-tool.sh take|check <file> [prefix|none] [min-length]"; exit 2; }
[[ $pre == none ]] && pre=""
[[ $min =~ ^[0-9]+$ ]] || { echo "min-length must be a number"; exit 2; }

if stat -c %s / >/dev/null 2>&1; then                  # GNU / BusyBox
  mode_of() { stat -c %A "$1"; }; size_of() { stat -c %s "$1"; }
else                                                  # macOS / BSD
  mode_of() { stat -f %Sp "$1"; }; size_of() { stat -f %z "$1"; }
fi

trim() { local v=$1; v=${v#"${v%%[![:space:]]*}"}; v=${v%"${v##*[![:space:]]}"}; printf '%s' "$v"; }

case $cmd in
  take)
    [[ ${3:-} ]] || { echo "take needs the platform's key prefix (use 'none' if it truly has none)"; exit 2; }
    if [[ -e $f || -L $f ]]; then echo "$f already exists. Move it aside first; nothing changed."; exit 1; fi
    dir=$(dirname "$f")
    if [[ ! -d $dir ]]; then
      (umask 077; mkdir -p "$dir") || { echo "Couldn't create $dir; nothing saved."; exit 1; }
    fi
    echo "Paste the value and press Return. It will not show on screen."
    IFS= read -rs tok; echo
    tok=$(trim "$tok")
    if [[ $tok =~ [[:space:]] ]]; then
      echo "That value has spaces or line breaks inside it. Nothing saved. Copy it again, exactly."; unset tok; exit 1
    fi
    if [[ -n $pre && $tok != "$pre"* ]] || (( ${#tok} < min )); then
      echo "That doesn't look right (wrong start or too short: ${#tok} characters). Nothing saved."; unset tok; exit 1
    fi
    tmp=$(umask 077; mktemp "$dir/.secret-tool.XXXXXX") || { echo "Couldn't write in $dir; nothing saved."; unset tok; exit 1; }
    printf '%s' "$tok" > "$tmp"; unset tok
    chmod 600 "$tmp"
    if [[ -e $f || -L $f ]]; then rm -f "$tmp"; echo "$f appeared meanwhile; nothing saved."; exit 1; fi
    mv "$tmp" "$f" || { rm -f "$tmp"; echo "Couldn't save $f; nothing saved."; exit 1; }
    echo "Saved $(size_of "$f") characters to $f (file mode $(mode_of "$f"), folder mode $(mode_of "$dir"))."
    [[ $(mode_of "$dir") == drwx------ ]] || echo "Note: other users can list $dir. A folder only you can open (chmod 700) is safer." ;;
  check)
    if [[ -L $f ]]; then echo "LINK: $f is a symbolic link; check the real file instead."; exit 1; fi
    [[ -f $f ]] || { echo "MISSING: $f"; exit 1; }
    echo "file mode $(mode_of "$f") (want -rw-------), folder mode $(mode_of "$(dirname "$f")") (want drwx------), $(size_of "$f") bytes"
    tok=$(<"$f"); tok=$(trim "$tok")
    if [[ -n $pre ]]; then
      [[ $tok == "$pre"* ]] && echo "prefix '$pre': yes" || echo "prefix '$pre': NO"
    fi
    (( ${#tok} >= min )) && echo "length ${#tok} (min $min): ok" || echo "length ${#tok} (min $min): TOO SHORT"
    unset tok ;;
  *) echo "unknown command $cmd"; exit 2 ;;
esac

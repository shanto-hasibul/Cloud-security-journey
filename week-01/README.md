# Week 01: Linux Basics

**Goal:** Learn the Linux command line, file permissions, and basic text searching, as the foundation for cloud security work.

**Environment:** Kali Linux in VMware on Windows. Bandit labs through SSH.

## Commands I practised

| Command | What it does | Why it matters in security |
| --- | --- | --- |
| pwd | Shows the current directory | Know where you are before you change or delete anything |
| ls, ls -l, ls -a | Lists files, with details, including hidden ones | Hidden files such as .ssh and .aws often hold secrets |
| cd | Moves between directories | Navigating servers over SSH |
| mkdir, touch | Creates directories and files | Setting up lab folders and notes |
| cp, mv, rm | Copies, moves or renames, and deletes files | rm has no recycle bin, so always check first |
| echo, cat | Writes text and reads files | Reading configs and logs |
| > and >> | Overwrites or appends to a file | One wrong > can erase a log or config |
| chmod | Changes file permissions | Wrong permissions cause real vulnerabilities |
| sudo, whoami | Runs a command as root, shows current user | Least privilege: work as a normal user, use sudo only when needed |
| find | Searches for files by size, owner, group | Finding suspicious files during an incident |
| grep | Shows only lines that match a word | Searching huge log files |
| sort and uniq | Sorts lines, finds unique or repeated lines | Spotting rare or repeated IP addresses in logs |
| strings | Shows readable text inside binary files | Inspecting a suspicious file without running it |
| base64 -d | Decodes base64 text | base64 is encoding, not encryption |
| file | Tells the type of a file | Identifying unknown files safely |

## File permissions

Permission strings such as -rw-r--r-- have three groups: owner, group, others. Read is 4, write is 2, execute is 1.

- 600: only the owner can read and write (private files, SSH keys)
- 644: owner reads and writes, everyone else reads
- 755: owner has full access, others read and execute (scripts, folders)
- 777 should never be used because anyone can change the file

On a directory, x means permission to enter it. When I removed x from my lab folder, cd failed with Permission denied.

## OverTheWire Bandit, levels 0 to 10

| Level | Challenge | Idea I used |
| --- | --- | --- |
| 0 | Connect with SSH and read a file | ssh, cat |
| 1 | File named with a dash | Use ./- so it is not treated as an option |
| 2 | File name contains spaces | Use quotes, or Tab completion |
| 3 | Hidden file | ls -a shows files starting with a dot |
| 4 | One readable file among many | file ./* to find the ASCII text |
| 5 | Find a file by size | find . -type f -size 1033c |
| 6 | Find a file by owner, group and size across the server | find / with several conditions, 2>/dev/null to hide errors |
| 7 | One word in a huge file | grep word file |
| 8 | The only line that appears once | sort file, then uniq -u |
| 9 | Readable text inside binary data | strings, then grep |
| 10 | Base64 encoded password | base64 -d |

## Mistakes and lessons

- Missing spaces in commands, for example ls-l, caused command not found. Commands, options and paths always need spaces between them.
- A typo in a file name (notes.tax) gives No such file or directory. Tab completion avoids this.
- Using > instead of >> overwrote my notes, a real lesson in how easily data is lost.
- Removing x from a directory blocked cd, which is a common cause of 403 errors on web servers.

## Key takeaways

1. Least privilege: use a normal user and sudo only when needed.
2. Permissions are a core security control.
3. grep, find, sort and uniq are daily tools for log analysis and incident response.
4. base64 is not encryption.

## Next week

Linux intermediate: processes, services, package managers, cron, logs, and hardening an Ubuntu VM.

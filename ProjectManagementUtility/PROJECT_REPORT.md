# Project Report: Automated Project Management Utility

**Course:** Unix and Shell Programming Laboratory (Problem Statement 25)
**Institution:** Siddaganga Institute of Technology, Department of CSE
**Submitted by:** Saugat

## 1. Abstract
This project is a menu-driven Bash application that automates common tasks on small programming projects: creating folders and files, searching code, counting lines, finding large files, taking backups and writing reports.

## 2. Introduction
Programmers repeat the same file and folder operations for every project. Shell scripting can automate them using standard Unix commands.

## 3. Problem Statement
Develop a utility that creates and manages programming project directories from a terminal menu.

## 4. Objectives
- Automate project setup.
- Search and measure source code.
- Protect work through backups.
- Learn shell programming concepts in practice.

## 5. Requirements
- Ubuntu Linux with Bash 4 or later
- find, grep, wc, awk, sort, du, tar, gzip, date (normally preinstalled)

## 6. Modules
| File | Functions | Purpose |
|---|---|---|
| main.sh | show_menu | Menu loop |
| project.sh | select_project, create_project, init_files, create_file, write_template | Setup |
| search.sh | search_code | Keyword search |
| analysis.sh | line_report, count_lines, find_large_files | Analysis |
| backup.sh | create_backup, generate_report, backup_menu | Backup and report |

## 7. Algorithms
**Create project:** read name → validate → reject if it exists → read language → make folders → write README.md.

**Initialize files:** select project → choose file or folder → if the file exists, ask before overwriting → write starter code.

**Search:** select project → read keyword → find source files → grep each one → print file, line number and text.

**Count lines:** find source files → count each with wc → add the counts with awk.

**Large files:** read size in KB → find larger files → sort by bytes, largest first → print in KB.

**Backup:** select project → build a timestamped name → compress with tar.

**Report:** select project → collect language, file count, folder count, disk usage and lines → save to a text file.

## 8. Unix Commands Used
| Command | Use |
|---|---|
| mkdir | Create folders |
| find | Locate files by name and size |
| grep | Search text; read the language from README.md |
| wc | Count lines, files and folders |
| awk | Add totals and format output |
| sort | Order files by size |
| du | Disk usage |
| tar | Compressed backup |
| date | Timestamps |
| read, echo, printf, cat | Input and output |

## 9. Implementation
- `source` loads the modules into main.sh.
- Arrays hold the project list and the source file conditions.
- `while` repeats the menus; `case` selects the action; `for` lists projects.
- Pipes connect commands; `>` writes files.
- Variables are quoted, and names are validated to block paths such as `../x`.
- Source extensions: c, h, cpp, py, java, sh, html, css, js.

## 10. Testing
| Test case | Expected result | Result |
|---|---|---|
| Create project "demo" | Folders and README created | Pass |
| Create "demo" again | Rejected | Pass |
| Name with a space | Rejected | Pass |
| Create main.c and main.py | Files created in src | Pass |
| Recreate main.c, answer n | File unchanged | Pass |
| Search "Hello" | Two matches with line numbers | Pass |
| Search missing word | "No matches" message | Pass |
| Count lines | 6 + 5 = 11, same as wc -l | Pass |
| Files over 2 KB | 20 KB then 5 KB | Pass |
| Non-numeric size | Error message | Pass |
| Create backup | Archive contains the project | Pass |
| Generate report | TXT file with correct counts | Pass |
| Invalid menu or project number | Error message | Pass |
| No projects | Asks to create one first | Pass |

## 11. Conclusion
The utility performs all six required tasks using Bash and standard Unix tools, and shows how small commands combine into a useful program.

## 12. Future Scope
- Delete and rename projects
- Restore a backup from the menu
- Case-insensitive search
- Skip blank lines and comments when counting

# Project Management Utility

Unix and Shell Programming Laboratory, Problem Statement 25: Automated Project Management Utility
Department of Computer Science and Engineering, Siddaganga Institute of Technology

## Introduction
A menu-driven Bash application to create and manage small programming project folders.

## Objectives
- Practise shell scripting: variables, functions, conditions, loops and case.
- Work with files and directories.
- Combine Unix utilities using pipes and redirection.

## Features
1. Create a new project (src, docs, tests, README.md)
2. Initialize project files and folders
3. Search source code for a keyword
4. Count lines of code
5. Find large files
6. Create a backup or generate a project report

## Installation (Ubuntu)
    unzip ProjectManagementUtility.zip
    cd ProjectManagementUtility
    bash install.sh

## Execution
    ./main.sh

## Project Structure
    ProjectManagementUtility/
    ├── main.sh            menu and module loading
    ├── modules/
    │   ├── project.sh     helpers, features 1 and 2
    │   ├── search.sh      feature 3
    │   ├── analysis.sh    features 4 and 5
    │   └── backup.sh      feature 6
    ├── workspace/         your projects
    ├── backups/           .tar.gz archives
    ├── reports/           text reports
    ├── install.sh
    ├── README.md
    └── PROJECT_REPORT.md

## Restoring a Backup
    tar -xzf backups/NAME_DATE_TIME.tar.gz -C some_folder

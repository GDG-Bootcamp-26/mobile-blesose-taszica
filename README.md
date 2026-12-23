# Taszica

Taszica is a Flutter mobile application designed to help university students manage their academic workload by recording assignments, projects, and tests, tracking completion status, and planning their weekly timetable.

## Project Overview

* Author: Blessing Oga Ese
* GitHub username: blesose
* Track: Mobile (Flutter)
* Status: Complete

## Problem Statement

Many university students struggle to keep track of their academic tasks and deadlines across different courses and platforms. This can lead to missed submissions, last-minute rushes, and poor time management. Taszica provides a simple solution by allowing students to record all their academic tasks in one place, mark them as completed, and plan their week with a timetable.

## Project Objectives

* Help university students track their assignments, projects, and tests in one place.
* Encourage responsible time management and task completion habits.
* Allow students to plan their weekly schedule with a timetable.
* Provide clear summaries of total, completed, and pending tasks.
* Send reminders for tasks due on the day.

## Features

* Add and record academic tasks with title, type (Assignment, Project, or Test), and due date.
* Mark tasks as completed with a single tap; counters and status update immediately.
* View all tasks, with separate screens for Home, Work (assignments), Projects, Tests, and Timetable.
* Edit and delete tasks via the task menu or by swiping; an Undo button appears after deletion.
* Search tasks by title and filter by All, Pending, or Completed.
* Weekly timetable from Monday to Friday, 8:00 to 20:00; add classes with subject, day, start time, end time, and room; long-press to delete.
* Local reminders at 09:00 on the due date of pending tasks; system notifications on phones and desktop, and a "Due today" list on the web.
* Light and dark theme switchable from the top right corner.
* Local saving of tasks and classes using `shared_preferences`.
* No account or internet connection required.

## Technologies and Tools

* Flutter
* Dart
* Visual Studio Code
* Android Studio
* Git and GitHub
* shared_preferences (local storage)
* Local notification service

## Project structure

```
lib/
  main.dart                      entry point, starts the reminder service
  app.dart                       MaterialApp and theme mode
  core/
    reminders/                   local notification service
    theme/                       brand colors and theme
    utils/formatters.dart        date and clock helpers
  data/
    models/                      Task, TaskType and ClassEntry
    repositories/                task and class repositories with saved versions
  features/
    shell/                       bottom bar and shared app state
    home/                        home screen and summary card
    tasks/                       add/edit form, task list, task tile, type screens
    timetable/                   weekly grid and add-class form
  shared/widgets/                header, field label, empty state, input style
test/                            repository and widget tests
```

## Run the app

1. Clone the repository:
 ```bash
git clone https://github.com/GDG-Bootcamp-26/mobile-blesose-taszica.git
cd mobile-blesose-taszica
```
2. Install dependencies:
```bash
flutter pub get
```
3. Start an emulator or connect a device, then run:
```bash
flutter run
```
## Not in this version

The app is built to stay small. These can be added later:

- calendar month view
- custom reminder time per task
- user registration and login
- backend, database or cloud synchronization
- Thank You
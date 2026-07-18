# Implementation Plan: Project Cleanup and Git Initialization

This plan outlines the steps to remove unnecessary files (tests, AI artifacts) and initialize a clean Git repository for the project.

## User Review Required

> [!WARNING]
> I will be deleting all test directories (`test/`, `ios/RunnerTests`, etc.) and AI-related files (`agents.md`, `.artifacts/`). Please ensure you do not need these for future reference.

> [!IMPORTANT]
> I will also remove non-mobile platform directories (`linux/`, `macos/`, `windows/`, `web/`) to keep the project focused on Android and iOS as per the "Only essential files" rule in `agents.md`.

## Proposed Changes

### File Cleanup

#### [DELETE] test/
- Remove default Flutter widget tests.

#### [DELETE] ios/RunnerTests/
- Remove iOS unit/UI test target files.

#### [DELETE] macos/RunnerTests/
- Remove macOS test target files.

#### [DELETE] agents.md
- Remove the AI instruction file.

#### [DELETE] linux/
#### [DELETE] macos/
#### [DELETE] windows/
#### [DELETE] web/
- Remove unused platform folders to minimize project size and complexity.

### Git Initialization

#### [ACTION] Git Init
- Initialize a new Git repository.
- Create a `.gitignore` that includes standard Flutter/Dart exclusions if not already present.
- Perform the first commit with the clean project state.

## Verification Plan

### Manual Verification
- Verify that the `lib/` and `assets/` folders remain intact.
- Verify that the app still builds for Android and iOS.
- Verify that the `.git` directory exists and the project has a clean commit history.

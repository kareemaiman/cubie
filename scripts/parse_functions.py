#!/usr/bin/env python3
"""
Cross-platform Automated Function & API Mapper Script
Parses source files (.dart, .py, .cpp, .h) in the project directory for inline
comments, docstrings, classes, and function declarations, generating functions.md.
"""

import os
import re
from pathlib import Path

# Directories to ignore
EXCLUDE_DIRS = {
    '.git', '.dart_tool', 'build', 'node_modules', 'venv', '.env', '__pycache__',
    '.idea', '.vscode', 'android', 'ios', 'web', 'linux', 'macos', 'windows'
}

# File extensions to parse
SUPPORTED_EXTENSIONS = {'.dart', '.py', '.cpp', '.h', '.hpp', '.c'}

# Patterns for extracting functions/classes/methods
DART_CLASS_PATTERN = re.compile(r'^\s*class\s+([A-Za-z0-9_]+)', re.MULTILINE)
DART_FUNC_PATTERN = re.compile(
    r'^\s*(?:[A-Za-z0-9_<>?,\s]+)\s+([A-Za-z0-9_]+)\s*\(([^)]*)\)\s*(?:async\s*)?\{',
    re.MULTILINE
)

PYTHON_CLASS_PATTERN = re.compile(r'^\s*class\s+([A-Za-z0-9_]+)', re.MULTILINE)
PYTHON_FUNC_PATTERN = re.compile(r'^\s*def\s+([A-Za-z0-9_]+)\s*\(([^)]*)\)', re.MULTILINE)

CPP_FUNC_PATTERN = re.compile(
    r'^\s*(?:[A-Za-z0-9_<>:*&\s]+)\s+([A-Za-z0-9_]+)\s*\(([^)]*)\)\s*\{',
    re.MULTILINE
)


def extract_comments_above(lines, line_idx):
    """Extract docstrings or /// / # comments appearing directly above line_idx."""
    comments = []
    curr = line_idx - 1
    while curr >= 0:
        line = lines[curr].strip()
        if line.startswith('///') or line.startswith('//') or line.startswith('#') or line.startswith('*'):
            cleaned = line.lstrip('/#* ').strip()
            if cleaned:
                comments.insert(0, cleaned)
            curr -= 1
        elif line.endswith('*/') or line.startswith('/*'):
            curr -= 1
        elif not line:
            curr -= 1
        else:
            break
        if len(comments) >= 5:  # Cap docstring preview lines
            break
    return " ".join(comments) if comments else "No docstring provided."


def parse_dart_file(content, lines):
    """Parse Dart source file for classes, functions, and methods."""
    items = []
    
    for idx, line in enumerate(lines):
        # Match Dart class
        class_match = DART_CLASS_PATTERN.match(line)
        if class_match:
            class_name = class_match.group(1)
            doc = extract_comments_above(lines, idx)
            items.append({
                'type': 'class',
                'name': class_name,
                'signature': line.strip(),
                'line': idx + 1,
                'doc': doc
            })
            continue

        # Match Dart function/method
        func_match = DART_FUNC_PATTERN.match(line)
        if func_match:
            func_name = func_match.group(1)
            if func_name not in ('if', 'for', 'while', 'switch', 'catch', 'setState'):
                doc = extract_comments_above(lines, idx)
                items.append({
                    'type': 'function',
                    'name': func_name,
                    'signature': line.strip().rstrip('{').strip(),
                    'line': idx + 1,
                    'doc': doc
                })
    return items


def parse_python_file(content, lines):
    """Parse Python source file for classes and def functions."""
    items = []
    for idx, line in enumerate(lines):
        class_match = PYTHON_CLASS_PATTERN.match(line)
        if class_match:
            class_name = class_match.group(1)
            doc = extract_comments_above(lines, idx)
            items.append({
                'type': 'class',
                'name': class_name,
                'signature': line.strip(),
                'line': idx + 1,
                'doc': doc
            })
            continue

        func_match = PYTHON_FUNC_PATTERN.match(line)
        if func_match:
            func_name = func_match.group(1)
            doc = extract_comments_above(lines, idx)
            items.append({
                'type': 'function',
                'name': func_name,
                'signature': line.strip(),
                'line': idx + 1,
                'doc': doc
            })
    return items


def parse_file(file_path):
    """Parses a single file and extracts structural items."""
    try:
        with open(file_path, 'r', encoding='utf-8', errors='ignore') as f:
            content = f.read()
            lines = content.splitlines()

        ext = file_path.suffix.lower()
        if ext == '.dart':
            return parse_dart_file(content, lines)
        elif ext == '.py':
            return parse_python_file(content, lines)
        else:
            return []
    except Exception as e:
        print(f"Error reading {file_path}: {e}")
        return []


def main():
    root_dir = Path(__file__).resolve().parent.parent
    output_file = root_dir / 'functions.md'

    print(f"Scanning workspace: {root_dir}")
    file_map = {}

    for path in root_dir.rglob('*'):
        if path.is_file():
            # Check exclusions
            parts = set(path.parts)
            if parts.intersection(EXCLUDE_DIRS):
                continue

            if path.suffix.lower() in SUPPORTED_EXTENSIONS:
                rel_path = path.relative_to(root_dir).as_posix()
                items = parse_file(path)
                if items or path.suffix.lower() in ('.py', '.dart'):
                    file_map[rel_path] = items

    # Generate functions.md
    with open(output_file, 'w', encoding='utf-8') as f:
        f.write("# Project Functions & API Directory (`functions.md`)\n\n")
        f.write("> **Notice:** This file is automatically generated by `scripts/parse_functions.py`.\n")
        f.write("> **Do not edit manually.** Run `python scripts/parse_functions.py` to regenerate.\n\n")

        f.write("## Table of Contents\n")
        for file_path in sorted(file_map.keys()):
            anchor = file_path.replace('/', '').replace('.', '').lower()
            f.write(f"- [{file_path}](#{anchor})\n")
        f.write("\n---\n\n")

        for file_path in sorted(file_map.keys()):
            f.write(f"### {file_path}\n\n")
            items = file_map[file_path]
            if not items:
                f.write("*No public functions or classes declared yet.*\n\n")
                continue

            f.write("| Type | Name / Signature | Line | Description |\n")
            f.write("| :--- | :--- | :--- | :--- |\n")
            for item in items:
                sig_clean = item['signature'].replace('|', '\\|')
                doc_clean = item['doc'].replace('\n', ' ').replace('|', '\\|')
                f.write(f"| `{item['type']}` | `{sig_clean}` | L{item['line']} | {doc_clean} |\n")
            f.write("\n")

    print(f"Successfully generated functions.md with {len(file_map)} source files indexed.")


if __name__ == '__main__':
    main()

#!/bin/bash
set -euo pipefail

TODAY=$(date "+%B %-d, %Y")
CUTOFF=$(date -v-7d "+%Y-%m-%d")

# Fetch top 10 trending repos from last 7 days
REPOS=$(gh api "search/repositories?q=created:>${CUTOFF}+stars:>50&sort=stars&order=desc&per_page=10" \
  --jq '.items[] | "- **\(.full_name)** (\(.language // "N/A")) ★\(.stargazers_count) — \(.description // "No description") — \(.html_url)"')

# Fetch top 5 productivity-focused repos (broader time window for reliability)
PRODUCTIVITY=$(gh api "search/repositories?q=topic:productivity+pushed:>${CUTOFF}&sort=stars&order=desc&per_page=5" \
  --jq '.items[] | "- **\(.full_name)** (\(.language // "N/A")) ★\(.stargazers_count) — \(.description // "No description") — \(.html_url)"')

# Fetch top 5 vibe coding repos (AI-assisted coding tools, agents, editors, prompts)
VIBE=$(gh api "search/repositories?q=topic:vibe-coding+pushed:>${CUTOFF}&sort=stars&order=desc&per_page=5" \
  --jq '.items[] | "- **\(.full_name)** (\(.language // "N/A")) ★\(.stargazers_count) — \(.description // "No description") — \(.html_url)"')

PROMPT="Today is ${TODAY}. Send a daily trending GitHub repos email to tuan.hoang@scale.com via Gmail MCP.

Subject: ⭐ Trending GitHub Repos — ${TODAY}

## Section 1: ⚡ Productivity Picks
These repos are tagged with the productivity topic on GitHub and were recently active:

${PRODUCTIVITY}

## Section 2: 🎨 Vibe Coding
AI-assisted coding tools, agents, editors, and creative builds — recently active:

${VIBE}

## Section 3: 🔥 Trending This Week
Top repos created in the last 7 days, sorted by stars:

${REPOS}

Format the email as clean HTML with three clearly separated sections:

1. **⚡ Productivity Picks** — amber/yellow accent strip at the top.

2. **🎨 Vibe Coding** — purple/violet accent strip. Repos about AI-assisted coding, agents, editors, prompt engineering, and creative builds. Write a 1-sentence blurb for each that highlights what makes it interesting for someone who codes with AI.

3. **🔥 Trending This Week** — the main section below. Assign each repo ONE category tag from:
   🤖 AI/ML · 🛠 Dev Tools · 📊 Data · 🔬 Research · ⚡ Productivity · 🎨 Creative · 🔐 Security · 🌐 Infrastructure · 📚 Knowledge
   Group repos by their category.

Each repo row in both sections should show:
- Repo name as a clickable link
- Language badge (small colored pill)
- Star count in gold/yellow
- Description

Keep it scannable. Sign off with: 'Repos created in the last 7 days · Sorted by stars · Powered by GitHub Search API'.

Send the email now via Gmail MCP."

echo "$PROMPT" | /Users/tuan.hoang/.local/bin/claude -p --dangerously-skip-permissions

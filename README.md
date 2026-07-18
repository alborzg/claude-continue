# Claude Continue Scheduler

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A simple but powerful tool to schedule "continue" commands for Claude AI agents running in cmux terminals.

## 🎯 Purpose

When working with Claude AI agents in cmux, you often need to send "continue" commands to keep agents working after they hit session limits or need confirmation. This tool automates that process, allowing you to:

- Schedule "continue" commands for specific times
- Select which agents should receive the commands
- Ensure proper input submission (sends "continue" + Enter)
- Run immediately or schedule for later

## 🚀 Quick Start

```bash
# Clone the repository
git clone git@github.com:alborzg/claude-continue.git
cd claude-continue

# Make the script executable
chmod +x claude_continue.sh

# Run interactively
./claude_continue.sh
```

## 📖 Usage

### Interactive Mode

1. **Run the script**:
   ```bash
   ./claude_continue.sh
   ```

2. **Select sessions**: Enter the numbers of the Claude agents you want to continue (e.g., `1,2`)

3. **Choose time**: Enter `now` for immediate execution or `HH:MM` for scheduling

4. **Confirm**: Type `y` to execute

### Command Line Examples

**Continue both agents immediately:**
```bash
echo -e "1,2\nnow\ny" | ./claude_continue.sh
```

**Schedule Agent 1 for 3:11 AM:**
```bash
echo -e "1\n03:11\ny" | ./claude_continue.sh
```

## 🔧 How It Works

The script uses cmux's CLI capabilities to:

1. **Send text**: Uses `cmux send --surface <uuid> "continue"` to type the command
2. **Press Enter**: Uses `cmux send-key --surface <uuid> "Enter"` to submit
3. **Handle errors**: Checks each step and logs results
4. **Schedule**: Uses the system's `at` command for delayed execution

## 📋 Available Claude Sessions

The script currently supports these predefined sessions:

| Number | Agent | Project | Task |
|--------|-------|---------|------|
| 1 | Agent 1 | Shelves | Implement on_loan status and return step for exchanges |
| 2 | Agent 2 | iOS App | Implement account design for issue #55 |

> **Note**: These are based on the current setup. The script can be easily extended to support more agents.

## 🛠️ Requirements

- **cmux**: Must be running with your Claude agents
- **at service**: Standard on macOS/Linux for scheduling
- **bash**: Any modern bash shell
- **GitHub CLI**: Only needed if you want to update the repository

## 📁 Installation

### From GitHub

```bash
git clone git@github.com:alborzg/claude-continue.git
cd claude-continue
chmod +x claude_continue.sh
```

### Manual Setup

1. Download `claude_continue.sh`
2. Make it executable: `chmod +x claude_continue.sh`
3. Update the `CLAUDE_SESSION_*` variables if you have different agents

## 🔄 Adding More Agents

To add more Claude agents:

1. Edit `claude_continue.sh`
2. Add new session variables following the pattern:
   ```bash
   CLAUDE_SESSION_3="SURFACE_UUID:Agent 3 (Project Name)"
   ```
3. Update the menu in the script to show your new agent
4. Add the case statement for your new session number

## 📊 Logging

All actions are logged to `~/claude_continue_log.txt` including:

- Timestamps of when commands were sent
- Success/failure status for each session
- Error messages if anything goes wrong

## ⏰ Managing Scheduled Jobs

**List scheduled jobs:**
```bash
atq
```

**Remove a scheduled job:**
```bash
atrm <job-number>
```

**View job details:**
```bash
at -c <job-number>
```

## 🔒 Safety & Security

- ✅ **No network access**: Only interacts with local cmux
- ✅ **No sensitive data**: Doesn't collect or transmit any information
- ✅ **Readable code**: Simple bash script, easy to audit
- ✅ **Error handling**: Graceful failure handling

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Built for cmux terminal multiplexer
- Designed for Claude AI workflows
- Inspired by the need to automate repetitive tasks

## 📞 Support

For issues or questions:

1. Check this README first
2. Review the script code
3. Open an issue on GitHub
4. Or contact: [alborzg](https://github.com/alborzg)

---

**Happy automating!** 🚀 Let your Claude agents work while you sleep!
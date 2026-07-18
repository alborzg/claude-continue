# Claude Continue Scheduler

A reusable script to send "continue" + Enter commands to your Claude agents at scheduled times.

## Features

- ✅ **Interactive session selection**: Choose which Claude agents to continue
- ✅ **Flexible scheduling**: Run immediately or schedule for any time
- ✅ **Proper input handling**: Sends "continue" + Enter key (not just "continue")
- ✅ **Logging**: All actions logged to `~/claude_continue_log.txt`
- ✅ **Error handling**: Robust error checking and reporting
- ✅ **Reusable**: Works for any future scheduling needs

## Usage

### Run immediately:
```bash
./claude_continue.sh
```
Then follow the prompts:
1. Enter session numbers (e.g., `1,2`)
2. Enter time as `now`
3. Confirm with `y`

### Schedule for later:
```bash
./claude_continue.sh
```
Then follow the prompts:
1. Enter session numbers (e.g., `1`)
2. Enter time as `HH:MM` (e.g., `03:11`)
3. Confirm with `y`

## Available Sessions

1. **Agent 1**: Shelves project - on_loan status implementation
2. **Agent 2**: iOS App - account design for issue #55

## How It Works

1. **Session Selection**: You choose which Claude agents need continuation
2. **Scheduling**: You specify when to run (now or specific time)
3. **Execution**: At the scheduled time, the script:
   - Sends "continue" text to the Claude terminal
   - Presses Enter key to submit the command
   - Logs success/failure for each session

## Requirements

- `cmux` must be running with the Claude agents
- `at` service must be running (standard on macOS)
- Bash shell

## Cleanup

To remove scheduled jobs:
```bash
atq  # List jobs
atrm <job-number>  # Remove specific job
```

## Examples

### Continue both agents now:
```bash
echo -e "1,2\nnow\ny" | ./claude_continue.sh
```

### Schedule Agent 1 for 3:11 AM:
```bash
echo -e "1\n03:11\ny" | ./claude_continue.sh
```

## Troubleshooting

- **"cmux not running"**: Make sure cmux is open with your Claude agents
- **"Invalid session number"**: Only use 1 or 2 for now
- **"Invalid time format"**: Use `HH:MM` (24-hour) or `now`

## Future Improvements

The script can be enhanced to:
- Auto-detect Claude sessions dynamically
- Support more agents
- Add email notifications
- Include retry logic for failed attempts

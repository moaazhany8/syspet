# \# Bug stories (3 per team, REAL ones, in our own words)

# 

# \## Bug 1: The pet was Scared while the machine was idle

# \- Real error (screenshot: `evidence/screenshots/bug1.png`): the pet turned Scared with the message "Guard dog: procs: unknown process apt-extracttemp (pid 47946) keeps the CPU busy". Later the same message appeared for mandb, ps and head. The CPU was only about 12% at that time.

# \- What we thought: that the guard dog had found a real suspicious process on the machine.

# \- What it really was: the check uses `ps -eo pcpu`, and that column is the CPU time divided by the age of the process. A process that was just started (apt, mandb, and even the `ps` and `head` commands that the guard dog itself runs every 10 seconds) shows a very high number for its short life. The guard dog saw the same name 3 times in a row and raised an event.

# \- The fix: we added `ps`, `mandb`, `apt`, `apt-extracttemp`, `dpkg` and later `head` to `config/allowed-processes.txt`. After that the pet stopped getting scared during the CPU stress test and became Tired at 01:32:58 as expected. (A better fix for later: ignore the guard dog's own pipeline, or measure CPU between two readings instead of using the lifetime average.)

# 

# \## Bug 2: <title>

# \- Real error:

# \- What we thought:

# \- What it really was:

# \- The fix:

# 

# \## Bug 3: <title>

# \- Real error:

# \- What we thought:

# \- What it really was:

# \- The fix:


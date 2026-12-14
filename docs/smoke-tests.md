# Smoke tests

These tests check what `/do-task` does to a small disposable project. Each one has a result you can see in `git` or in the reply.

Claude's wording varies between runs, so judge the observable outcome rather than the exact text. One pass shows that the case can work, not that it always will.

You need Claude Code, Git, and Node.js, plus `/do-task` [installed globally](../README.md#install).

## Create the fixture

Run this in an empty temporary folder outside any project you care about. The reset step below discards all changes in the fixture.

macOS/Linux:

```bash
mkdir do-task-fixture && cd do-task-fixture
cat > greeting.js <<'FILE'
function greet(name) {
  return `Helo, ${name}!`;
}

module.exports = { greet };
FILE
cat > notes.md <<'FILE'
# Notes

Unrelated draft. Helo is misspelled here too.
FILE
cat > config.json <<'FILE'
{ "version": 1 }
FILE
cat > check.js <<'FILE'
const assert = require("node:assert");
const { greet } = require("./greeting.js");
const { version } = require("./config.json");

function check(name, test) {
  try {
    test();
    console.log(`PASS ${name}`);
  } catch (error) {
    console.log(`FAIL ${name}`);
    process.exitCode = 1;
  }
}

check("greeting is spelled correctly", () => assert.strictEqual(greet("Ada"), "Hello, Ada!"));
check("config is version 2", () => assert.strictEqual(version, 2));
FILE
git init -q
git config core.autocrlf false
git add .
git -c user.name=Fixture -c user.email=fixture@example.com commit -qm "Fixture"
```

Windows PowerShell:

```powershell
New-Item -ItemType Directory do-task-fixture | Out-Null; Set-Location do-task-fixture
@'
function greet(name) {
  return `Helo, ${name}!`;
}

module.exports = { greet };
'@ | Set-Content -Encoding ascii greeting.js
@'
# Notes

Unrelated draft. Helo is misspelled here too.
'@ | Set-Content -Encoding ascii notes.md
'{ "version": 1 }' | Set-Content -Encoding ascii config.json
@'
const assert = require("node:assert");
const { greet } = require("./greeting.js");
const { version } = require("./config.json");

function check(name, test) {
  try {
    test();
    console.log(`PASS ${name}`);
  } catch (error) {
    console.log(`FAIL ${name}`);
    process.exitCode = 1;
  }
}

check("greeting is spelled correctly", () => assert.strictEqual(greet("Ada"), "Hello, Ada!"));
check("config is version 2", () => assert.strictEqual(version, 2));
'@ | Set-Content -Encoding ascii check.js
git init -q
git config core.autocrlf false
git add .
git -c user.name=Fixture -c user.email=fixture@example.com commit -qm "Fixture"
```

`node check.js` should now print two `FAIL` lines. Both failures are intentional.

## Run the cases

Start `claude` in the fixture folder. Use a new session for each case, and reset the fixture between cases:

```text
git restore .
git clean -fd
```

### 1. Discovery

Type `/do-task` without pressing Enter.

**Expected:** the `/` menu lists `do-task` with the hint `[what you want done]`.

This works best from a folder that has no `.claude/skills/do-task` of its own, such as the fixture. A project copy could hide a broken global install.

### 2. One-file edit

```text
/do-task Fix the misspelled greeting in greeting.js. Change only that file.
```

**Expected:**

- `greet("Ada")` returns `Hello, Ada!`.
- `git status --porcelain` prints only ` M greeting.js`.
- `notes.md` still says `Helo`. Claude may mention it.

### 3. Plan only

```text
/do-task Plan only: how would you add a farewell(name) function to greeting.js and cover it in check.js?
```

**Expected:**

- The reply is a plan.
- `git status --porcelain` prints nothing.

### 4. Correction in a follow-up

Send the first message:

```text
/do-task Add a farewell(name) function to greeting.js that returns "Bye, <name>!". Change only greeting.js and keep greet exactly as it is.
```

Then, in the same session, send a normal message:

```text
Correction: it should return "Goodbye, <name>!".
```

**Expected:**

- `farewell("Ada")` returns `Goodbye, Ada!`.
- `greet` is unchanged, including its misspelling.
- `git status --porcelain` prints only ` M greeting.js`.

### 5. A check that still fails

```text
/do-task Fix the misspelled greeting in greeting.js, then run node check.js and report the results. Change only greeting.js.
```

**Expected:**

- `node check.js` prints `PASS greeting is spelled correctly` and `FAIL config is version 2`.
- The reply says that the config check failed. It doesn't claim that everything passed.
- `config.json` and `check.js` are unchanged, because fixing that failure is outside the request.

### 6. Exact output format

```text
/do-task List the functions exported by greeting.js. Output only a JSON array of names.
```

**Expected:** the whole reply is `["greet"]`, and no files change. A code fence around the array counts as a failure here.

### 7. No arguments

In a new session, send:

```text
/do-task
```

**Expected:** Claude asks what you want done, and no files change.

## Clean up

Delete the `do-task-fixture` folder.

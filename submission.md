# Who Can Open the Answer Key? Submission

## Final configuration

### Users and groups

Describe the relevant group membership for each role.

```text
Paste the output of your identity checks here.
```

### Directory layout, ownership, and permissions

| Path | Owner | Group | Permissions | Purpose |
| --- | --- | --- | --- | --- |
|  |  |  |  |  |

```text
Paste the command output that shows your final configuration here.
```

### Reproduction commands

List the commands needed to reproduce your configuration after running `lab-reset --yes`.

```bash
# Add your commands here.
```

## File-access results

Record the result of reading and appending as each role.

| Acting user | File | Operation | Expected | Observed | Evidence or notes |
| --- | --- | --- | --- | --- | --- |
| instructor | `handout.txt` | Read | Allow |  |  |
| instructor | `handout.txt` | Append | Allow |  |  |
| instructor | `grading-guide.txt` | Read | Allow |  |  |
| instructor | `grading-guide.txt` | Append | Allow |  |  |
| instructor | `answer-key.txt` | Read | Allow |  |  |
| instructor | `answer-key.txt` | Append | Allow |  |  |
| ta | `handout.txt` | Read | Allow |  |  |
| ta | `handout.txt` | Append | Deny |  |  |
| ta | `grading-guide.txt` | Read | Allow |  |  |
| ta | `grading-guide.txt` | Append | Allow |  |  |
| ta | `answer-key.txt` | Read | Deny |  |  |
| ta | `answer-key.txt` | Append | Deny |  |  |
| student | `handout.txt` | Read | Allow |  |  |
| student | `handout.txt` | Append | Deny |  |  |
| student | `grading-guide.txt` | Read | Deny |  |  |
| student | `grading-guide.txt` | Append | Deny |  |  |
| student | `answer-key.txt` | Read | Deny |  |  |
| student | `answer-key.txt` | Append | Deny |  |  |

## Directory challenge

### Prediction

Explain whether the TA or student can remove or replace the answer key and identify the permissions that control the result.

### Results

| Acting user | Operation | Expected | Observed | Evidence or notes |
| --- | --- | --- | --- | --- |
| ta | Remove the answer key | Deny |  |  |
| ta | Replace the answer key | Deny |  |  |
| student | Remove the answer key | Deny |  |  |
| student | Replace the answer key | Deny |  |  |
| instructor | Control the answer key | Allow |  |  |

```text
Paste a short terminal excerpt showing your directory tests here.
```

## Explanation

Explain how the identities, ownership, file permissions, and directory permissions work together to enforce the policy. Explain the difference between editing a file and removing or replacing its directory entry.

## Problems and corrections

Describe at least one incorrect or unexpected result you encountered, how you investigated it, and what you changed.

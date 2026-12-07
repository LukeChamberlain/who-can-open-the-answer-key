# Who Can Open the Answer Key?

In this project, you will gain hands-on experience (i) translating an access-control policy into Linux users, groups, ownership, and permissions and (ii) testing whether Linux actually enforces that policy. A secondary objective of this project is to help you understand why protecting a file requires thinking about the permissions on its containing directories.

In this project, you will configure access to three fictional course files on a local Linux system. You will work with the following access-control concepts:

- User and group identities
- Owner, group, and other permission classes
- Read, write, and execute permissions
- File permissions and directory permissions
- Least privilege
- Positive and negative security testing

An instructor wants to distribute a handout, collaborate with a teaching assistant on a grading guide, and keep an answer key private. The Linux system must enforce the following policy:

| File | Instructor | TA | Student |
| --- | --- | --- | --- |
| `handout.txt` | Read and edit | Read only | Read only |
| `grading-guide.txt` | Read and edit | Read and edit | No access |
| `answer-key.txt` | Read and edit | No access | No access |

For this project, **edit** means appending a line to an existing file. The instructor must also be the only one of these three roles who can remove or replace the answer key.

You have three ways of running this project:

- We recommend Docker Desktop on macOS or Windows. It provides the Docker engine and the `docker compose` command used by this project.
- You can use Docker Engine with the Compose plugin on Linux.
- You can use another Docker-compatible runtime that supports Compose files, but course support may be limited.

The provided container is intentionally insecure. All names and file contents are fictional. Work only inside this local container.

[[PAGEBREAK]]

To start, unzip the project package, start Docker, and open a terminal in the extracted `who-can-open-the-answer-key` folder. Then run:

Terminal window

```bash
docker compose build
docker compose up -d
docker compose exec lab bash
```

You should now see a prompt similar to:

```text
root@course-server:/srv/course-lab#
```

You are the administrator inside a disposable Linux container. Run:

```bash
show-lab
```

This displays the three existing accounts and the starting ownership and permissions. The container provides these ordinary accounts:

- `instructor`
- `ta`
- `student`

The fictional course files begin in `/srv/course-lab`.

Now you are ready to start the project. Complete the following tasks:

1. **Inspect the starting system.** Record the identity and group membership of each role. Record the ownership and permissions of the course directory and all three files.
2. **Plan the access-control design.** Decide which groups, file owners, group owners, permission bits, and directories you need. Your design must implement the entire policy table.
3. **Configure the roles.** Create any groups you need and add the existing accounts to them. Do not replace the provided accounts or grant them administrator privileges.
4. **Configure the handout.** The instructor must be able to read and edit it. The TA and student must be able to read it but must not be able to edit it.
5. **Configure the grading guide.** The instructor and TA must be able to read and edit it. The student must not be able to read or edit it.
6. **Configure the answer key.** The instructor must be able to read and edit it. The TA and student must not be able to read or edit it.
7. **Protect the answer key's directory entry.** The TA and student must not be able to remove the answer key or rename another file over it. The instructor must retain control of it.
8. **Test every requirement.** Test both allowed and denied operations while acting as each ordinary account. Record the expected and observed results.
9. **Explain your design.** Explain how the identities, ownership, file permissions, and directory permissions work together to enforce the policy.

I recommend that you complete these tasks in order. Later tests depend on the identities, groups, and paths established by your earlier work.

[[PAGEBREAK]]

Treat the access-policy table as the specification. You may reorganize the three files into subdirectories when needed. Do not modify the container image, helper scripts, or existing account names to bypass the problem.

For this final-project exercise, you may use AI tools as permitted by the final-project policy. Keep all work inside the local container, do not give an AI tool passwords or other credentials, and verify every command and security claim yourself. Your report should distinguish between the AI's suggestions and the behavior you directly observed.

As you work, use the `as-role` helper to act as each ordinary account:

Terminal window

```bash
as-role instructor
as-role ta
as-role student
```

Run `id` after switching roles so your evidence shows whose permissions Linux evaluated. Type `exit` to return to the administrator shell.

You can also test a single command without opening another shell:

```bash
as-role ta cat /srv/course-lab/handout.txt
```

When testing an append, keep the redirection inside the role's shell. Otherwise, the administrator shell may perform the redirection before the role is changed. For example:

```bash
as-role ta sh -c 'printf "%s\n" "TA test" >> /path/to/file'
```

For each role and each file, test both of the following operations:

1. Read the file.
2. Append a line to the file.

This produces 18 file-access results. An allowed command should succeed. A prohibited command should fail, usually with `Permission denied`. Locking everyone out does not satisfy the policy because the required allowed operations must continue to work.

After the read and append tests work, investigate the directory challenge. Before testing, predict what will happen and explain which directory permission controls the result. Then perform these checks as both the TA and the student:

1. Attempt to remove the answer key.
2. Create a harmless replacement file in `/tmp`.
3. Attempt to rename the replacement file over the answer key.
4. Confirm as the instructor that the original key still exists and has the expected contents.

Save the commands that create your configuration before attempting the directory challenge. If a prohibited operation succeeds, record what happened and restore the lab before trying a revised design.

[[PAGEBREAK]]

The following commands may be useful:

- `id` shows a user's user ID and group memberships.
- `ls -l` shows file ownership and permissions.
- `ls -ld` shows the permissions on a directory itself.
- `stat` gives a detailed view of ownership and permissions.
- `groupadd` creates a group.
- `usermod` changes group membership.
- `chown` and `chgrp` change ownership.
- `chmod` changes permission bits.
- `mkdir` creates a directory.
- `mv` moves or renames a file.
- `cat` reads a file.
- `rm` attempts to remove a file.

Useful manual pages include:

```bash
man chmod
man chown
man usermod
man ls
```

Some techniques you will find useful:

- **Check the acting identity.** Run `id` in the same shell as your test. This prevents an administrator test from being mistaken for an ordinary-user test.
- **Read symbolic permissions carefully.** Separate the owner, group, and other permission classes before deciding which class Linux will use.
- **Inspect every directory in the path.** Access to a file depends on being able to traverse its parent directories.
- **Test denied operations.** A configuration is not verified until you try the actions that should fail.
- **Retest allowed work after a fix.** A change that protects the key may also prevent the instructor or TA from doing required work.
- **Use fictional test content.** Do not place real grades, passwords, or personal information in the container.

The command below restores the intentionally insecure starting state. It removes your permission changes, directory changes, and test results, so save your evidence first.

```bash
lab-reset --yes
```

[[PAGEBREAK]]

I have provided a `submission.md` file that you will use to write up your results. This is the file you will submit and be graded on.

In this file, provide the following information:

1. Your final directory layout, user and group memberships, owners, and permissions.
2. The commands needed to reproduce your configuration from a reset lab.
3. A table containing the expected and observed result for all 18 read and append tests.
4. Your prediction and results for the answer-key removal and replacement tests.
5. Terminal evidence showing at least one allowed and one denied action under the same identity.
6. An explanation of how your design enforces the policy, including the difference between protecting a file's contents and protecting its directory entry.
7. A short description of any incorrect result you encountered and how you corrected it.

For this project, 100 points are available:

- **15 points - Handout policy:** All three roles receive exactly the required read and edit access.
- **15 points - Grading-guide policy:** The instructor and TA can collaborate while the student is excluded.
- **20 points - Answer-key policy:** Only the instructor can read and edit the answer key.
- **20 points - Directory challenge:** The TA and student cannot remove or replace the key, while the instructor retains control.
- **15 points - Verification:** The submission includes complete, clearly identified tests of allowed and denied actions.
- **15 points - Explanation and reproducibility:** The design is explained accurately and can be reproduced from the submitted commands.

Before submitting, save your evidence and leave the container shell:

```bash
exit
```

Then stop and remove the lab container:

```bash
docker compose down
```

Submit your completed `submission.md` file and any required screenshots on Canvas.

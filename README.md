# Who Can Open the Answer Key?

This package creates a disposable Linux environment for the CS 465 access-control assignment. Begin with `assignment-instructions.md` or `assignment-handout.pdf`. Record your work in `submission.md`.

The container contains three ordinary accounts named `instructor`, `ta`, and `student`, plus three fictional course files in `/srv/course-lab`.

The starting permissions are intentionally insecure. Completing the assignment means changing the Linux ownership, groups, file permissions, and directory permissions until they enforce the policy in `assignment-handout.pdf`.

## What you need

- Docker Desktop, Docker Engine, or another Docker-compatible runtime
- A terminal

## Start the lab

Open a terminal in this folder and run:

```sh
docker compose build
docker compose up -d
docker compose exec lab bash
```

Your shell inside the container starts as `root`, the lab administrator. Run this to inspect the starting state:

```sh
show-lab
```

You may now use ordinary Linux commands such as `chown`, `chgrp`, `chmod`, `mkdir`, `mv`, `ls`, `id`, and `stat` to implement the policy.

## Act as each role

Use `as-role` to open a shell as one of the three ordinary accounts:

```sh
as-role instructor
as-role ta
as-role student
```

Run `id` after switching roles so your evidence shows whose permissions Linux is evaluating. Type `exit` to return to the administrator shell. The accounts do not have passwords because access happens through the local administrator shell.

You can also run one command as a role without opening another shell:

```sh
as-role ta cat /srv/course-lab/answer-key.txt
as-role student sh -c 'printf "%s\n" "test line" >> /srv/course-lab/handout.txt'
```

## Reset the lab

The reset command removes your permission changes and restores the original three files. Save any evidence you need before running it.

```sh
lab-reset --yes
```

## Stop the lab

Leave the container shell, then run this from your computer:

```sh
docker compose down
```

All names and contents in this package are fictional. Perform the assignment only inside this local container.

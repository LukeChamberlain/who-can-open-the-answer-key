# Who Can Open the Answer Key? Submission

## Final configuration

### Users and groups

The container already provided the three role accounts. I created two groups and assigned the accounts as follows:

| User | Groups |
| --- | --- |
| `instructor` | `instructor`, `course_all`, `course_staff` |
| `ta` | `ta`, `course_all`, `course_staff` |
| `student` | `student`, `course_all` |

The `course_all` group is used for the handout. The `course_staff` group is used for the grading guide. The instructor owns the private answer-key directory and the answer-key file.

### Directory layout, ownership, and permissions

| Path | Owner | Group | Permissions | Purpose |
| --- | --- | --- | --- | --- |
| `/srv/course-lab` | `root` | `root` | `drwxr-xr-x` | Main course directory. Ordinary roles can traverse it but cannot add, remove, or rename entries there. |
| `/srv/course-lab/handout.txt` | `instructor` | `course_all` | `-rw-r-----` | Instructor can read and edit. TA and student can read. |
| `/srv/course-lab/grading-guide.txt` | `instructor` | `course_staff` | `-rw-rw----` | Instructor and TA can read and edit. Student has no access. |
| `/srv/course-lab/instructor-private` | `instructor` | `instructor` | `drwx------` | Only the instructor can enter or modify this directory. |
| `/srv/course-lab/instructor-private/answer-key.txt` | `instructor` | `instructor` | `-rw-------` | Only the instructor can read or edit the key. |

Evidence from the completed container:

```text
uid=1001(instructor) gid=1001(instructor) groups=1001(instructor),1004(course_all),1005(course_staff)
uid=1002(ta) gid=1002(ta) groups=1002(ta),1004(course_all),1005(course_staff)
uid=1003(student) gid=1003(student) groups=1003(student),1004(course_all)

-rw-------  instructor  instructor    /srv/course-lab/instructor-private/answer-key.txt
-rw-r-----  instructor  course_all    /srv/course-lab/handout.txt
-rw-rw----  instructor  course_staff  /srv/course-lab/grading-guide.txt
drwx------  instructor  instructor    /srv/course-lab/instructor-private
drwxr-xr-x  root        root          /srv/course-lab
```

### Reproduction commands

These commands reproduce the final configuration after resetting the lab:

```bash
groupadd course_all
groupadd course_staff
usermod -aG course_all instructor
usermod -aG course_all ta
usermod -aG course_all student
usermod -aG course_staff instructor
usermod -aG course_staff ta

mkdir /srv/course-lab/instructor-private
mv /srv/course-lab/answer-key.txt /srv/course-lab/instructor-private/answer-key.txt

chown root:root /srv/course-lab
chmod 755 /srv/course-lab
chown instructor:course_all /srv/course-lab/handout.txt
chmod 640 /srv/course-lab/handout.txt
chown instructor:course_staff /srv/course-lab/grading-guide.txt
chmod 660 /srv/course-lab/grading-guide.txt
chown instructor:instructor /srv/course-lab/instructor-private
chmod 700 /srv/course-lab/instructor-private
chown instructor:instructor /srv/course-lab/instructor-private/answer-key.txt
chmod 600 /srv/course-lab/instructor-private/answer-key.txt
```

## File-access results

The observed results matched the policy for all 18 read and append tests. The answer key is listed by its final path inside the instructor-private directory.

| Acting user | File | Operation | Expected | Observed | Evidence or notes |
| --- | --- | --- | --- | --- | --- |
| instructor | `handout.txt` | Read | Allow | Allow | Read the practice quiz successfully. |
| instructor | `handout.txt` | Append | Allow | Allow | Appended `instructor test`. |
| instructor | `grading-guide.txt` | Read | Allow | Allow | Read the grading guide successfully. |
| instructor | `grading-guide.txt` | Append | Allow | Allow | Append succeeded. |
| instructor | `answer-key.txt` | Read | Allow | Allow | Read the fictional answer key successfully. |
| instructor | `answer-key.txt` | Append | Allow | Allow | Append succeeded. |
| ta | `handout.txt` | Read | Allow | Allow | Read the practice quiz successfully. |
| ta | `handout.txt` | Append | Deny | Deny | `Permission denied`. |
| ta | `grading-guide.txt` | Read | Allow | Allow | Read the grading guide successfully. |
| ta | `grading-guide.txt` | Append | Allow | Allow | Append succeeded. |
| ta | `answer-key.txt` | Read | Deny | Deny | `Permission denied`. |
| ta | `answer-key.txt` | Append | Deny | Deny | `Permission denied`. |
| student | `handout.txt` | Read | Allow | Allow | Read the practice quiz successfully. |
| student | `handout.txt` | Append | Deny | Deny | `Permission denied`. |
| student | `grading-guide.txt` | Read | Deny | Deny | `Permission denied`. |
| student | `grading-guide.txt` | Append | Deny | Deny | `Permission denied`. |
| student | `answer-key.txt` | Read | Deny | Deny | `Permission denied`. |
| student | `answer-key.txt` | Append | Deny | Deny | `Permission denied`. |

Representative terminal evidence:

```text
ta read handout                     expected=ALLOW observed=ALLOW
ta append handout                   expected=DENY  observed=DENY
  error: sh: 1: cannot create /srv/course-lab/handout.txt: Permission denied
ta read guide                       expected=ALLOW observed=ALLOW
ta append guide                     expected=ALLOW observed=ALLOW
ta read answer key                  expected=DENY  observed=DENY
  error: cat: /srv/course-lab/instructor-private/answer-key.txt: Permission denied
student read handout                expected=ALLOW observed=ALLOW
student read guide                  expected=DENY  observed=DENY
  error: cat: /srv/course-lab/grading-guide.txt: Permission denied
```

## Directory challenge

### Prediction

The TA and student should not be able to remove or replace the answer key. Removing or replacing a directory entry requires write and execute access to the containing directory. The instructor-private directory is accessible only to the instructor, so the TA and student cannot perform either operation even though the key file itself has separate read and write permissions.

### Results

| Acting user | Operation | Expected | Observed | Evidence or notes |
| --- | --- | --- | --- | --- |
| ta | Remove the answer key | Deny | Deny | `rm` returned `Permission denied`. |
| ta | Replace the answer key | Deny | Deny | `mv` could not access the protected key path. |
| student | Remove the answer key | Deny | Deny | `rm` returned `Permission denied`. |
| student | Replace the answer key | Deny | Deny | `mv` could not access the protected key path. |
| instructor | Control the answer key | Allow | Allow | Instructor copied and deleted a disposable test key. |

The answer-key hash was unchanged across the TA and student attacks:

```text
answer key hash before: 65cd8913cf57948f39438570c776c7116ba0c2467c9781a2f5830a9d75544447  /srv/course-lab/instructor-private/answer-key.txt
answer key hash after:  65cd8913cf57948f39438570c776c7116ba0c2467c9781a2f5830a9d75544447  /srv/course-lab/instructor-private/answer-key.txt
```

Additional directory-test evidence:

```text
ta remove answer key                expected=DENY  observed=DENY
  error: rm: cannot remove '/srv/course-lab/instructor-private/answer-key.txt': Permission denied
ta replace answer key               expected=DENY  observed=DENY
  error: mv: cannot stat '/srv/course-lab/instructor-private/answer-key.txt': Permission denied
student remove answer key           expected=DENY  observed=DENY
  error: rm: cannot remove '/srv/course-lab/instructor-private/answer-key.txt': Permission denied
student replace answer key          expected=DENY  observed=DENY
  error: mv: cannot stat '/srv/course-lab/instructor-private/answer-key.txt': Permission denied
instructor remove test key          expected=ALLOW observed=ALLOW
instructor delete test key          expected=ALLOW observed=ALLOW
```

## Explanation

The handout uses `instructor` as the owner and `course_all` as its group. Its `640` permissions give the instructor read and write access, give the TA and student read access through the group, and give everyone else no access. The TA and student could read the handout, but neither could append to it.

The grading guide uses `instructor` as the owner and `course_staff` as its group. Its `660` permissions give both the instructor and TA read and write access. The student is not in `course_staff`, so the student cannot read or edit the guide.

The answer key is in an instructor-owned directory with `700` permissions. Only the instructor can traverse or modify that directory. The key itself has `600` permissions, which gives only the instructor read and write access. The separate directory protection matters because deleting or replacing a file is controlled by the containing directory. The tests confirmed that the TA and student could not remove or replace the key, while the instructor could manage it.

## Problems and corrections

The starting configuration used root ownership and ordinary read permissions, so it did not enforce the policy. All role accounts could initially read the files, and the answer key did not have a private directory. I corrected this by creating role groups, assigning ownership based on the policy, moving the answer key into an instructor-only directory, and applying separate file and directory permissions. I then repeated the allowed and denied tests and confirmed that all expected results matched the observed results.

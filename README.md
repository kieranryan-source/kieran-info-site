# kieran-info-site

Personal info site (`index.html`) plus a "no peeking" page (`no_peeking.html`).

The site has a hidden secret-word challenge: read all twelve cards and a secret
word is revealed, which can be traded for a small reward in person.

## Two states & how to switch

The site can be in one of two states, each preserved on its own branch:

| State    | Branch             | What visitors see                                                        |
| -------- | ------------------ | ------------------------------------------------------------------------ |
| `open`   | `challenge-open`   | Challenge running — the secret word is revealed, reward available.        |
| `closed` | `challenge-closed` | Challenge ended — word removed from the page, "already claimed" message.  |

`main` is whatever is **currently live** (served by GitHub Pages). Today it is
the **closed** state.

### Switch with one command

```bash
./switch.sh open      # put the challenge back on (word live again)
./switch.sh closed    # end the challenge (word removed, "already claimed")
```

The script copies the chosen version of `index.html` onto `main`, commits, and
pushes. No force-push, no history rewriting. The secret word only ever exists on
the `challenge-open` branch — it never lands on the live site while closed.

### Editing content

Edit the relevant branch (`challenge-open` or `challenge-closed`), commit, push,
then run `./switch.sh <state>` to roll your change onto the live site.

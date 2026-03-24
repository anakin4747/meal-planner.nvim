
## Git Best Practices

- **Commit Often:** Make small, focused commits.
- **Descriptive Messages:** Use clear, imperative commit messages.
- **Test Driven Development:**
  - Write tests before implementing features or fixes.
  - Create the failing test first and make that one commit
  - Implement the logic to pass the test in proceeding commits
  - Prefer testing through the plugin's public interface (ex commands,
    keymaps, autocommands) over calling internal Lua functions directly.
    If the plugin exposes a `:Command`, test by running `vim.cmd("Command")`
    rather than calling the underlying function.
- **.gitignore:** Exclude build artifacts and sensitive files.
- **No Secrets:** Never commit passwords or API keys.
- **Whitespace:** Never leave trailing whitespace
- **Atomic:** Always ensure your commits are logical atomic units

Commit every logical atomic addition or change using git. Each commit should
represent one coherent unit of work (e.g. add a helper function, fix a bug,
update the flake). Do not batch unrelated changes into a single commit. Commit
messages should be concise and written in the imperative mood.

## Best practices

Use 4 space indenting.

Never go beyond three levels of indenting.

Refactor into smaller functions to improve readibility.

Used guard clauses to avoid nesting when it lowers the complexity of the code.

Do not introduce any dead code, if your changes result in code no longer being
used then remove the dead code.

If your changes invalidate comments correct the comments or remove them.

Ensure your changes match the style of the codebase.

Never introduce any requested functionality that is not covered by a test.

Ensure the code you add does not duplicate code already present in the
codebase. Always reuse the code in the codebase when possible.

Always implement the simplest solution to pass the test.

## Code review

After creating a commit code review your work. Ensure your changes fit the Best
practices above.

Fix the code accordingly in new commits.

Ask the following questions to see how the code can be made cleaner:
- Did your change create any dead code?
- Did your change invalidate some comments?
- Is your change in the style of the codebase?
- Can guard clauses be used to avoid indenting?
- Can this code be refactored into a function to improve readibility?
- Is this commit atomic and only focused on one topic?
- Did anything unrelated get included in the commit by accident?
- Does this code reuse functionality already present in the codebase?
- Did the commit duplicate any functionality already present in the codebase?
- Is there a simplier way to implement this solution?
- Did you add anything extra functionality that doesn't have a corresponding
  test?


# TODOs

- use nix flakes to define the build environment
- create the boilerplate for a neovim plugin that is tested with plenary-busted
- create a makefile that has the default target of running the tests inside the
  nix build environment


## Meal planning ideas

Ways to plan meals inside neovim for the next few months:

- Weekly meal plan buffer: a 7-day grid showing breakfast/lunch/dinner slots,
  navigable with standard vim motions.
- Each slot can reference a recipe by name from the local recipes database.
- `:MealPlanner week` subcommand to open the current week's plan.
- Plans stored as YAML files (one per week) so they are source controllable and
  diffable.
- `:MealPlanner shopping-list` subcommand that aggregates ingredients from all
  recipes in the current week's plan into a deduplicated shopping list buffer.

## Local deals ideas

How the plugin could surface deals from retailers:

- A configurable list of shell commands or URLs that return JSON deal data
  (e.g. Kroger public API, Flipp API, or a user-supplied scraper script).
- `:MealPlanner deals` subcommand that runs the configured fetcher and opens a
  buffer listing deals relevant to ingredients in the current week's plan.
- Deals data cached locally (e.g. `~/.local/share/nvim/meal-planner/deals/`)
  with a configurable TTL so network calls are not made on every open.
- No credentials stored in the plugin; users supply their own API keys via
  environment variables or a local config file excluded from source control.

## Recipes database

- provide a way to curate a recipes database that can be source controlled
- Recipes stored as individual YAML files under a configurable directory
  (default: `~/.config/nvim/meal-planner/recipes/`).
- `:MealPlanner recipes` subcommand to browse the recipes database in a buffer.
- `:MealPlanner new-recipe {name}` subcommand to create a new recipe file from a template.

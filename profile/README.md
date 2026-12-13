# One-Ply · IMC Prosperity 5

Our team for [IMC Prosperity](https://prosperity.imc.com): a 5-round algorithmic + manual trading competition.
Each round we write one Python trader, backtest it, analyse it on our team site and submit.

## Get set up (once, about 10 minutes, no tech knowledge needed)

1. **Accept two invites** (check your email):
   - **GitHub:** join the One-Ply organisation ([github.com/One-Ply](https://github.com/One-Ply)).
   - **Tailscale:** join the team network. Sign in **with GitHub** when it asks.
2. **Paste one line** and wait. It installs everything (Git, Python, Tailscale, VS Code, our `willy`
   tool), connects you to the team network, downloads our repos and checks it all works. No questions.

   **Windows:** Start menu → type **PowerShell** → Enter → paste:
   ```powershell
   irm https://raw.githubusercontent.com/One-Ply/.github/main/install.ps1 | iex
   ```
   **Mac:** open **Terminal** → paste:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/One-Ply/.github/main/install.sh | bash
   ```
   Click **Yes** / **Allow** / **Log in** whenever a window asks. When it says **All set!**, VS Code and
   the team site open by themselves.

Stuck? Run `willy run doctor`: it says exactly what to fix. Still stuck? Post a screenshot in Discord.

## Every day

| You want to… | Type |
|---|---|
| get the team's latest code and docs | `willy run update` |
| start a new trader | `willy run new r1_my_idea` |
| backtest it (then it asks to share it with the team) | `willy run bt traders/r1_my_idea.py 1` |
| look at results and market data | `willy site` |
| check your setup when something breaks | `willy run doctor` |
| see every command | `willy` |

## How we play a round

1. **Read the brief twice.** Position limits and IMC's hints are often the whole edge.
2. **Look before modelling.** Open the round in the site's *Advanced analytics*: it says what each product is (stable, mean-reverting, trending, option, basket…) and what to try first.
3. **Write the strategy** in a copy of the blueprint (`willy run new`), backtest, and check the *fills*, not just the PnL.
4. **Distrust great backtests.** Check results hold on a day you didn't tune on. Most "amazing" relationships aren't real.
5. **Submit early, then improve.** Write what we submitted and why in `prosperity-research/rounds/`.

## Where things live

| Repo / site | What |
|---|---|
| [imc-prosperity-5](https://github.com/One-Ply/imc-prosperity-5) | the code: traders, notebooks, the `willy` tool |
| [prosperity-research](https://github.com/One-Ply/prosperity-research) | reading: the primer (start here), the round workflow, notes on the best past write-ups, a deep-dive course (fair value, filters, market making and Avellaneda–Stoikov, econometrics, stat arb, options, overfitting), round notes |
| [prosperity-vis](https://github.com/One-Ply/prosperity-vis) | the analysis site's code |
| [team site](https://prosperity.tailb04e6a.ts.net) | every backtest and round's data, with charts and analytics (only on the team network: Tailscale on) |
| Discord | chat; new backtests, data and site updates are posted automatically |

## Ground rules

- A trader is **one self-contained file**: only the standard library and `datamodel`. That's how IMC runs it.
- **Never commit passwords, tokens or webhook links.**
- Pull before you start (`willy run update`) and commit small, often, with a clear message.

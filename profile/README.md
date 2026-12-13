# One-Ply · IMC Prosperity 5

Our team for [IMC Prosperity](https://prosperity.imc.com): a 5-round algorithmic + manual trading competition.
Each round we write one Python trader, backtest it, analyse it on our team site and submit.

## Get set up (once, about 10 minutes, no tech knowledge needed)

1. **Accept two invites** (check your email; ask in Discord if you haven't got them):
   - **GitHub:** join the One-Ply organisation ([github.com/One-Ply](https://github.com/One-Ply)). This gives you the code.
   - **Tailscale:** join our team network. This gives you the team site. Details [below](#tailscale-what-it-is-and-how-to-join).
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

## Tailscale: what it is and how to join

### What is it?

Tailscale makes a **private network just for our team's devices**, like a group chat but for computers.
Once your laptop is on it, it can reach our **team server** (and the other teammates' machines) as if we
were all on the same Wi-Fi, from anywhere: home, uni, a café.

- **Why we use it:** our team site (every backtest, the round data, the analytics) lives on a server that is
  **not on the public internet**. Only devices in our Tailscale network can open it. So nobody else can see
  our work, and you never need a password or token for it: the site knows who you are because Tailscale
  told it.
- **Later:** it lets us spread big backtest runs across everyone's laptops, because the machines can talk to
  each other directly.
- **What it does *not* do:** it isn't a VPN that sends all your internet traffic somewhere. Your normal
  browsing, Netflix, uni Wi-Fi etc. are untouched. It only carries traffic **between our team's devices**.
- **Cost and limits:** free (Tailscale's Personal plan, up to 6 people). Your devices are only visible to
  the team network's members.
- **On or off:** it's a small app (system tray on Windows, menu bar on Mac). It should be **on** (connected)
  whenever you want the team site or want `willy run bt` to upload. It starts with your computer.

### How to join (step by step)

1. **Get the invite.** An admin (Alex) sends you a Tailscale invite, by email or as a link in Discord.
2. **Open the invite link** and click **Accept / Join**. When it asks how to sign in, choose **GitHub**
   and use **the same GitHub account** you use for One-Ply. That's how the team site will show your name.
3. **That's it for the website part.** The one-line installer (step 2 above) then installs the Tailscale
   app and opens its sign-in. Pick **GitHub** again, click **Connect**, and you're in.
   - **Windows:** a browser tab opens by itself.
   - **Mac:** the Tailscale app opens. Allow it if macOS asks (System Settings may ask you to approve a
     "VPN configuration": click **Allow**), then click **Log in**.
4. **Check it worked:** the Tailscale icon shows **Connected**, and the team site opens:
   [prosperity.tailb04e6a.ts.net](https://prosperity.tailb04e6a.ts.net). Or run `willy run doctor`: both
   Tailscale lines should be ✓.

**If something goes wrong:**
- *"The site won't load"* → open the Tailscale app and check it says Connected. If it says Logged out, log in
  with GitHub.
- *"You need an invite / no access"* → you signed in with a different account (e.g. Google instead of GitHub),
  or the invite wasn't accepted. Log out in the Tailscale app and sign in with the invited GitHub account.
- *Uni computer that won't let you install apps* → use your own laptop; lab machines usually block it.

### For admins: inviting someone

1. Go to [login.tailscale.com](https://login.tailscale.com) → **Users** → **Invite users**.
2. Either **enter their email**, or use the **Copy invite link** tab (role: Member) → **Generate & copy invite
   link** and send it in Discord. Make **one link per person**.
   - Unused invite links **expire after 30 days**; there's no setting to make them last longer. Just make a
     new one when needed. Emailed invites can be resent from **Users** (filter `status:invited`).
   - **Once someone has joined, their access doesn't expire.** Only the unused invite does.
3. When they've joined, they appear under **Users**, and their laptops under **Machines** (with an owner
   column). Remove someone from **Users**, and remove a device from **Machines** → ⋯ → Remove.

Six people maximum on the free plan, and the team server doesn't count as a person.

## Every day

| You want to… | Type |
|---|---|
| get the team's latest code and docs | `willy run update` |
| start a new trader | `willy run new r1_my_idea` |
| backtest it (then it asks to share it with the team) | `willy run bt traders/r1_my_idea.py 1` |
| look at results and market data | `willy site` |
| try many parameter values at once, on everyone's laptops | `willy run sweep traders/r1_my_idea.py 1 -p KELP.edge=1,2,3` |
| run one backtest on someone else's laptop | `willy run bt traders/r1_my_idea.py 1 --remote` |
| check your setup when something breaks | `willy run doctor` |
| see every command | `willy` |

## Sharing computer power

Everyone's laptop has a small **backtest helper** (turned on by the installer). When a teammate runs a
sweep, free laptops on the team network pick up the backtests and send the results to the team site
(**Workers & sweeps** page: live progress, a heatmap, and the most robust settings outlined).
- It runs at **low priority**, uses **at most half your CPU cores**, and **pauses when your laptop is busy**, so it
  won't slow you down while you code.
- `willy run worker --status` shows who's online. `willy run worker --stop` stops yours;
  `willy run worker --autostart off` stops it starting with your laptop.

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

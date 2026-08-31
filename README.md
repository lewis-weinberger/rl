> rl: a logical roguelike

A dungeon crawling game implemented in
[Prolog](https://en.wikipedia.org/wiki/Prolog), inspired by
[Rogue](https://en.wikipedia.org/wiki/Roguelike).

You can play the game here: [TODO](https://lewis-weinberger.github.io/posts)

# Usage

The game is written for the [SWI-Prolog](https://www.swi-prolog.org/)
implementation of Prolog.
It is intended to be played in the browser, however you can also test
it from command line or at the Prolog prompt.

> [!TIP]
> The `?` command will print a list of possible commands.

## Playing in the browser

The game uses the WASM build of SWI-Prolog provided by
[npm-swipl-wasm](https://github.com/SWI-Prolog/npm-swipl-wasm),
which can be installed as an NPM package. You will need to install
[Node.js](https://docs.npmjs.com/downloading-and-installing-node-js-and-npm)
to use this.

```sh
git clone git@github.com:lewis-weinberger/rl.git
cd rl

# The provided build.sh packages the web assets into pkg/
./build.sh bundle

# You can either run your own HTTP(s) server or use
# the http-server provided by NPM. This will serve
# the pkg/ directory at http://0.0.0.0:8080
./build.sh run
```

## Playing from the command line

There is a CLI version of the game, but it is a bit clunky as it has mostly
been used for debugging. It needs
[SWI-Prolog](https://www.swi-prolog.org/Download.html) to be installed
(however Node.js is not required).

```sh
git clone git@github.com:lewis-weinberger/rl.git
cd rl

# The provided build.sh can run the CLI version
./build.sh test
```

Unlike the web version, input is line buffered in the CLI version. At the `>`
prompt you can type commands:

```
> ?
```

> [!TIP]
> The command `Q` will exit the game.

## Playing from the Prolog prompt

To take full advantage of the relational nature of Prolog, you can also query
the game's predicates at the prompt. For example:

```sh
git clone git@github.com:lewis-weinberger/rl.git
cd rl

# Start a Prolog prompt
swipl src/cli.pl
```

```prolog
% Example: for the given initial game state, query the possible
% coordinates (X, Y) into which the player is able to move.

?- state:initial_state(S), helpers:can_move(S, X, Y).

S = ...,
X = Y, Y = 1 ;

S = ...,
X = 1, Y = 2 ;

S = ...,
X = 1, Y = 3 ;

S = ...,
X = 2, Y = 1 ;

etc.
```

# AI Disclaimer

> [!NOTE]
> Whilst the source code for this project has *not* been written by AI agents
> (the mistakes are all human!), large language models (LLMs) have occasionally
> been used to help troubleshoot and identify the origin of bugs. These models
> are accessed via free-tier chatbots (ChatGPT, Gemini, GitHub Copilot, etc.).

# License

[ISC](./LICENSE)

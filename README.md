# rl
> a logical roguelike

![Screenshot](screenshot.png)

A dungeon crawling game implemented in the logic programming language
[Prolog](https://en.wikipedia.org/wiki/Prolog), inspired by
[Rogue](https://en.wikipedia.org/wiki/Roguelike).

> [!NOTE]
> You can play the game here: [TODO](https://lewis-weinberger.github.io)

## Usage

The game is written for the [SWI-Prolog](https://www.swi-prolog.org/)
implementation of Prolog.
It is intended to be played in the browser, however you can also test
it from command line or at the Prolog prompt.

> [!TIP]
> In the game, the `?` command will print a list of possible commands.

### Playing in the browser

The game uses the WASM build of SWI-Prolog provided by
[npm-swipl-wasm](https://github.com/SWI-Prolog/npm-swipl-wasm),
which can be installed as an NPM package. You will need to install
[Node.js](https://docs.npmjs.com/downloading-and-installing-node-js-and-npm)
to use this.

```sh
# clone this repository
git clone git@github.com:lewis-weinberger/rl.git
cd rl

# The provided build.sh packages the web assets into pkg/
./build.sh bundle

# You can either run your own HTTP(s) server or use
# the http-server provided by NPM. This will serve
# the pkg/ directory at http://0.0.0.0:8080
./build.sh run
```

### Playing from the command line

There is a CLI version of the game, but it is a bit clunky as it has mostly
been used for debugging. It needs
[SWI-Prolog](https://www.swi-prolog.org/Download.html) to be installed
(however Node.js is not required).

```sh
# clone this repository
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
> In the game, the command `Q` will exit the game (without saving).

### Playing from the Prolog prompt

To take full advantage of the relational nature of Prolog, you can also query
the game's predicates at the prompt. For example:

```sh
# clone this repository
git clone git@github.com:lewis-weinberger/rl.git
cd rl

# Start a Prolog prompt
swipl src/cli.pl
```

```prolog
% Example: for the given initial game state, query the possible
% coordinates (X, Y) into which the player is able to move.

?- state:initial_state(S), helpers:can_move(S, X, Y).

S = state(...),
X = Y, Y = 1 ;

S = state(...),
X = 1, Y = 2 ;

S = state(...),
X = 1, Y = 3 ;

S = state(...),
X = 2, Y = 1 ;

etc.
```

## Disclaimer

> [!NOTE]
> Whilst the source code for this project has **not** been written by AI agents
> (*the mistakes are all human!*), large language models (LLMs) have
> occasionally been employed to help troubleshoot errors.
>
> The models were accessed via free-tier chatbots (ChatGPT, Gemini,
> GitHub Copilot, etc.) and asked to identify bugs in problematic predicate(s).
> They were *sometimes* able to find the issue(s) but a human always wrote the
> fixes.

## License

[ISC](./LICENSE)

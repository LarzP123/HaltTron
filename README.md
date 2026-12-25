# Haltron

A small programming language with two big promises: **every program finishes**, and **nothing you write can crash**.

```elm
--| a place on the screen
spot:
  x::int
  y::int

--| puts 1*2*...*n into result
factorial n::int,result::int 20:
  s result=1
  i n>1:
    factorial n-1,result
    s result=result*n

main:
  s result=0 #int
  s spots=((1,2),(3,4)) #[spot,100]
  factorial 5,result
  p result,'\n'           -- 120
  p 10/0,'\n'             -- err, not a crash
  foreach place in spots:
    p place.x,'\n'        -- 1 and 3
```

- **It always ends.** Loops and self-calls need a known limit, or the program won't build. The `20` above is the most calls `factorial` can make.
- **It never crashes.** Bad math gives `err`, and array positions loop around, so `a[-1]` is the last spot.
- **Indents are 2 spaces.** Tabs give an error. In text, write `\t` for a tab.
- **There are only subroutines.** They give things back by changing what you pass them.
- **Text is an array of chars.** There's no string type.

## Signs

| Sign | What it's for |
|---|---|
| `x::int` | The type of a field or an argument. Names can't have a `-` in them. |
| `s x=5 #int` | Makes a new variable. |
| `x#char` | The same bytes as another type, so `10#char` is `'a'`. Text gets read as a number, so `"42"#int` is 42. |
| `[int,100]` | An array that fits 100 ints. |
| `a[5]` | Spot 5 of an array. The first one is 0. |
| `a[2..5]` | Spots 2, 3 and 4. Only for `foreach` and `foreachpair`. |
| `a.len` `a.max` | How many spots are used, and how many fit. |
| `(1,2,3)` | Things to fill an array or a type with. |
| `+ - * / % ^` | Math. `%` is modulo, so `7%3` is 1. `^0.5` is a square root. |
| `= != < > <= >=` | Compares. |
| `&` `\|` | And, or. |
| `a@x@b` | Xor: true if just one of them is true. |
| `a@n@b` | Nor: true if both are false. |
| `-- note` | A note for people. |
| `--\| label` | Goes right above a type, a field or a subroutine, and says what it is. |

## Types

`int`, `float`, `char` and `bool` are all 4 bytes. Saving one as another keeps the bytes the same:

```elm
main:
  s letter='a' #char
  s number=letter #int
  p number,'\n'              -- 10
  s yes=number #bool
  p yes,'\n'                 -- true, because it isn't 0
  s nothing=null #int
  s letter=nothing
  p letter,'\n'              -- null
```

Chars have their own numbers:

| Chars | Numbers |
|---|---|
| `'0'` to `'9'` | 0 to 9 |
| `'a'` to `'z'` | 10 to 35 |
| `'A'` to `'Z'` | 36 to 61 |
| space | 62 |
| the other signs on a keyboard | 63 to 94 |
| everything else | 95 to 255 |

So `'7'+1` is 8. Files and the screen still use normal characters, they're changed on the way in and out.

`null` and `err` stay what they are in every type. The one to watch out for is `int` and `float`, because floats store numbers in a different way. The bytes of an int 5 are a tiny number in a float, not 5.0. Use `toFloat` and `toInt` to keep the number instead:

```elm
main:
  s count=5 #int
  s x,y=5 #float
  toFloat count,x
  p x/2,' ',y/2,'\n'         -- 2.5 2.5
```

A number you write yourself just works, like the `y=5` above. So does math that mixes them, like `count*0.5`.

## Words typed after the program's name

`main` can take arguments. They're filled in from what's typed after the program's name, so this one runs with `./hello.exe bob 3`:

```elm
main name::[char,50],times::int:
  foreach turn in 0..times 100:
    p "hi ",name,'\n'
```

Numbers and text that weren't typed are `null` and empty, and a word that doesn't fit the type is `err`. A list like `words::[[char,50],20]` takes every word that's left.

## Drawing in a window

```elm
main:
  s screen #[[int,320],200]
  window "colors",320,200
  foreach turn in 0..600:
    foreach y in 0..200:
      foreach x in 0..320:
        color (x+turn)%256,y,128,screen[y][x]
    draw screen
```

You can resize it, and F11 makes it fill the whole screen. `draw` shows at most 60 pictures a second, so this runs for 10 seconds. Closing the window ends the program.

`held` and `mouse` are for games. This one moves a square with W, A, S, D or the mouse:

```elm
main:
  s screen #[[int,160],100]
  s x=80,y=50,moveX,moveY #int
  s up,left,down,right,click #bool
  window "square",160,100
  foreach turn in 0..600:
    held "w",up
    held "a",left
    held "s",down
    held "d",right
    mouse moveX,moveY,click
    s x=x+moveX/8,y=y+moveY/8
    s:up y=y-1
    s:left x=x-1
    s:down y=y+1
    s:right x=x+1
    s screen=null
    foreach row in 0..8:
      foreach column in 0..8:
        s screen[y+row][x+column]=16777215
    draw screen
```

`held` also knows `"left"`, `"right"`, `"up"`, `"down"`, `"space"`, `"shift"`, `"ctrl"`, `"alt"`, `"enter"`, `"tab"`, `"backspace"` and `"escape"`. `mouse` says how far the mouse moved since the last time you asked. The window holds on to the mouse until you press Escape, and clicking the window takes it back.

## Use it

You need gcc. This builds a program and runs it, or shows what's wrong and on which line:

```sh
./halt hello.halt
```

Anything after the file name goes to the program. Add this folder to your PATH to use `halt` from anywhere.

`cost` writes a cost report, `hello.cost.html`, instead of the C file:

```sh
./haltron.exe hello.halt cost
```

It has the worst case of every subroutine with constants, like `O(5n)` instead of `O(n)`, the bound of each variable, and the max ops, runs and share of each line, colored by share. Every loop and self-call has a limit, so every bound is a hard limit. [Report for the compiler](https://larzp123.github.io/HaltTron/cost.html).

The compiler is written in Haltron and compiles itself. It turns a program into C, and gcc turns that into an exe, so you can also do it in two steps:

```sh
./haltron.exe hello.halt
gcc -O2 hello.c -o hello.exe
```

After changing the compiler, have it build the next version of itself:

```sh
./haltron.exe haltron.halt
gcc -O2 -s haltron.c -o haltron.exe
```

## Docs

[Read the docs](https://larzp123.github.io/HaltTron/). GitHub makes them again from the compiler's code on every merge. To make them yourself:

```sh
mkdir docs
./haltron.exe docs.halt
gcc -O2 docs.c -o docs.exe
./docs.exe
./haltron.exe haltron.halt cost
mv haltron.cost.html docs/cost.html
```

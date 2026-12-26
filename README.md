# Haltron

A small programming language with two big promises: **every program finishes**, and **nothing you write can crash**.

```elm
spot:  --| a place on the screen
  x::int
  y::int
factorial n::int,result::int 20:  --| puts 1*2*...*n into result
  s result=1
  i n>1 factorial n-1,result
    s result=result*n
main:
  s result=0#int,spots=((1,2),(3,4))#[spot,100,together]
  factorial 5,result
  w result,'\n'           -- 120
  w 10/0,'\n'             -- err, not a crash
  foreach Spot.x:
    w Spot.x,'\n'         -- 1 and 3
```

- **It always ends.** Loops and self-calls need a known limit, or the program won't build. The `20` above is the most calls `factorial` can make.
- **It never crashes.** Bad math gives `err`, and array positions loop around, so `a[-1]` is the last spot.
- **Indents are 2 spaces.** Tabs give an error. In text, write `\t` for a tab.
- **There are only subroutines.** They give things back by changing what you pass them: an argument is the thing itself, not a copy.
- **Text is an array of chars.**

## Including other files

Put one `include` per line before any code. For example, in `game.halt` write

```halt
include "joe.halt"
main:
  greet "Joe"
```

In `joe.halt` write

```halt
greet name::[char]:
  w "Hello ",name,'\n'
```

Build with `haltron game.halt`. The result is one `game.exe`. All files share the same types and subroutines, so give the program just one `main`.

Paths are relative to the file containing the include. For example, `include "lib/joe.halt"` can load a file that itself uses `include "../common.halt"`. A shared file is compiled once. Up to 256 source files can be loaded together, including the entry file and any test file.

## Short forms

Declare several groups on one line with `s place#int,ready#bool,name#[char,40]`. A type applies to the names since the previous type, so `s x,y#int,z#float` makes two ints and a float. The old space before `#` still works. For an existing name, `s place="42"#int` still casts the text to an int. To shadow an outer name in a block, declare it first with `s place#int` and assign it on the next line.

Use `HALT:done` or `w:ready "go"` for a single conditional command. Subroutine calls work the same way. Keep `i` for blocks and branches. For example, `i end=next HALT:letter=','&end>place` checks the second condition only when the first one is true.

Give a new output its type right at the call, as in `toFloat 4,value#float`. Inside an expression, put `~` in the output position, as in `s n=toInt(toFloat(4,~),~)#int`. Each call gets one result slot. For an output array whose size the routine leaves open, use a direct call with a sized output.

Use `s n++`, `s n--`, `s n+=2`, `s n-=2`, `s n*=2` or `s n/=2`. Keep the decrement against the name and leave a space before a comment, as in `s n-- -- one less`.

`map addWord state,~ ("s","w","i","e")` runs the call once per item in order. With an array, write `map addWord state,~ names`. Here `~` stands for the current item.

Use `foreach letter in text at pos:` to get the zero-based position of each item. On a slice like `text[2..5]`, positions start at 2. Both names are local to the loop. Assigning to `letter` changes the array. Assigning to `pos` only affects the current iteration.

```halt
foreach letter in text at pos:
  w pos," ",letter,'\n'
```

## Math functions

Use these directly in expressions. Arguments can be nested, as in `s volume=clamp(abs(level),0,100)#int`.

| Function | Result |
|---|---|
| `min(a,b)`, `max(a,b)`, `abs(x)` | Smaller, larger, or absolute value. |
| `clamp(x,low,high)` | Limits x to the inclusive range. Reversed bounds give `err`. |
| `floor(x)`, `ceil(x)`, `round(x)` | Round down, up, or to the nearest whole value. Ties go away from zero. |
| `sin(x)`, `cos(x)`, `tan(x)` | Angles are in radians. |
| `arcsin(x)`, `arccos(x)`, `arctan(x)` | Return radians. Sine and cosine inverses need inputs from -1 to 1. |
| `atan2(y,x)` | Angle of the point (x,y) in radians, accounting for the quadrant. |
| `log(x)` | Natural logarithm of a positive number. |

`min`, `max`, `abs` and `clamp` keep integer precision when all inputs are integers. Otherwise the result is a float. All other functions return floats, including rounding. Invalid inputs and nonfinite results give `err`.

## Signs

| Operator or syntax | Description |
|---|---|
| `x::int` | The type of a field or an argument. |
| `s x=5#int` | Makes a new variable. |
| `x#char` | The same bytes as another type, so `10#char` is `'a'`. Text gets read as a number, so `"42"#int` is 42. |
| `[int,100]` | An array that fits 100 ints. |
| `[spot,100,split]` | An array of your own type. It has to say how it's stored, `together` or `split`. |
| `a[5]` | Spot 5 of an array. The first one is 0. |
| `a[2..5]` | Spots 2, 3 and 4. Only for `foreach` and `foreachpair`. |
| `a.len` `a.max` | How many spots are used, and how many fit. |
| `(1,2,3)` | Things to fill an array or a type with. |
| `+ - * / % ^` | Math. `%` is modulo, so `7%3` is 1. `^0.5` is a square root. |
| `= != < > <= >=` | Compares. Text only works with `=` and `!=`, and any `null` or `err` inside it doesn't count. |
| `&` `\|` | And, or. |
| `a@x@b` | Xor: true if just one of them is true. |
| `a@n@b` | Nor: true if both are false. |
| `-- note` | A note for people. |
| `--\| label` | Attaches documentation to a type, field, subroutine or command. Put it on the same line or just above. Use `--` for general notes. |

## Commands

Most commands are one lowercase letter. They only count at the start of a line or after an `i` or `e`, so variables can have the same names.

| Command | Description |
|---|---|
| `w "hi ",name,'\n'` | Writes arguments consecutively without a trailing newline. |
| `r line` | Reads a line of console input. |
| `y again` | Reads a yes/no response into a Boolean. |
| `s x=5` | Assigns a value. |
| `i x=1 w "one"` | Executes a conditional block. Indent nested statements by two spaces. |
| `e i x=2 w "two"` | Tests an additional condition if preceding branches failed. |
| `e w "other"` | Executes the fallback branch. |
| `x n 1,"one"\|2,"two"\|"many"` | Selects the first matching case or the default value. |
| `concat name,"!"` | Appends text or a character. |
| `clobber name,0,3,start` | Copies the half-open range [0, 3) into `start`. |
| `startsWith` `find` | Tests a prefix or locates a substring. |
| `selectPath "a.txt",file` | Opens the Windows Save As dialog and returns the selected path. |
| `print page,ok` | Prints text or a pixel buffer using the Windows print dialog. |
| `windowsAccount account` | Returns the current Windows account. |
| `inGroup group,member` | Checks token membership by group name or SID. |
| `authRequest` | Sends an HTTPS request with Windows authentication. |
| `httpsListen` `httpsGet` `callerInGroup` `httpsReply` `httpsClose` | Handles one authenticated HTTPS GET request at a time. |
| `webRequest` | Sends an HTTP or HTTPS request. |
| `j 1,6,roll` | Generates a random integer from 1 through 6. |
| `z 100` | Suspends execution for 100 ms. |
| `k letter` | Reads a keypress. |
| `g` `d` `c` | Creates a window, renders a pixel buffer, or encodes an RGB color. |
| `h` `m` | Reads key state or relative mouse motion. |
| `a sum=5 "it should be 5"` | Asserts a test condition. |
| `HALT` | Returns from the current subroutine. Exits the program in `main`. |

A switch goes anywhere a value goes. They can go inside each other too. A switch runs to the end of the line, so it needs brackets if something comes after it:

```elm
main:
  foreach dogs in 0..4:
    s size=x dogs 0,"no"|1,"one"|x dogs 2,"two"|"many"#[char,10]
    w size,(x dogs 1," dog"|" dogs"),'\n'
```

To leave a loop early, put the loop in its own subroutine and use `HALT` there:

```elm
whereIs text::[char],letter::char,place::int:  --| finds where letter is in text, or -1
  s place=0
  foreach other in text:
    HALT:other=letter
    s place=place+1
  s place=-1
main:
  s place#int
  whereIs "hello",'l',place
  w place,'\n'               -- 2
```

The [docs](https://larzp123.github.io/HaltTron/words.html) list every word.

## Windows sign-in

`windowsAccount` writes the account running the program, or empty text if the name doesn't fit or can't be read. `inGroup` checks the current Windows access token. A group change can require a fresh sign-in. Use a qualified name like `"CONTOSO\\Readers"` or a numeric SID. Only `true` grants access. A missing or disabled SID gives `false` and a failed lookup or check gives `err`.

```elm
main:
  s account#[char,512],member#bool
  windowsAccount account
  inGroup "CONTOSO\\Readers",member
  w:member=true "Welcome ",account,'\n'
```

For a trusted site, use `authRequest` with a method, sign-in mode, DNS host (optionally with a port), path, body, answer and status. It always uses HTTPS, checks the certificate and doesn't follow redirects. It doesn't expose tickets to program code. Use `"kerberos"` for Kerberos only, or `"negotiate"` to allow Windows to fall back to NTLM under its intranet sign-in policy. A site can allow anonymous access, so a successful status alone doesn't prove who signed in.

```elm
main:
  s answer#[char,4096],status#int
  authRequest "GET","kerberos","app.example.org:8443","/hello","",answer,status
  w status,'\n',answer,'\n'
```

### Checking a remote caller

A standalone program can use Windows HTTP.sys. The machine needs a trusted certificate bound to the HTTPS port and permission for the program's account to register the exact URL prefix. For Kerberos, the DNS name and HTTP service principal must match the server's Windows identity. The commands don't change those settings.

This example handles up to ten requests or timeouts. `httpsGet` waits 0 to 60000 milliseconds per call. It returns `false` for a timeout or a request it answered itself, including a 401 sign-in challenge. It returns `err` on failure. Only `true` makes the caller available. The target includes the query string.

```elm
main:
  s opened,ready,allowed,sent#bool,target#[char,1024]
  httpsListen "https://app.example.org:8443/","kerberos",opened
  HALT:opened!=true
  foreach attempt in 0..10:
    httpsGet 5000,target,ready
    i ready=true callerInGroup "CONTOSO\\Readers",allowed
      i allowed=true&target="/hello" httpsReply 200,"Hello",sent
      e httpsReply 403,"Forbidden",sent
  httpsClose
```

`httpsListen` accepts the same two modes as the client. Use one listener and reply before reading again. `callerInGroup` checks the token Windows authenticated for this request. It gives `err` without a caller. `httpsReply` sends a status from 200 to 599 and up to 65536 characters of plain text. It releases the caller even on failure. `httpsClose` closes the listener and any outstanding request.

## Types

`int`, `float`, `char` and `bool` are all 4 bytes. Saving one as another keeps the bytes the same:

```elm
main:
  s letter='a'#char,number=letter#int
  w number,'\n'              -- 10
  s yes=number#bool
  w yes,'\n'                 -- true, because it isn't 0
  s nothing=null#int
  s letter=nothing
  w letter,'\n'              -- null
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
  s count=5#int,x,y=5#float
  toFloat count,x
  w x/2,' ',y/2,'\n'         -- 2.5 2.5
```

A number you write yourself just works, like the `y=5` above. So does math that mixes them, like `count*0.5`.

## Arrays of your own types

An array of a type you made has to say how it's stored:

```elm
spot:
  x::int
  y::int
main:
  s near=((1,2),(3,4))#[spot,100,together],far=near#[spot,100,split]
  w far[1].y,'\n'            -- 4
```

- `together` keeps every item in one piece: `xy xy xy`. Best if you mostly use whole items.
- `split` keeps every field in one piece: `xxx yyy`. Best for going through one field of many items.

You use both the same way, and copying from one to the other works. An argument says it too, like `spots::[spot,split]`. `split` has two limits: the type can't have an array in it, and an item has to be copied before you can pass it as a whole.

A loop doesn't need two names. `Spot` with a capital is one of the `spots`:

```elm
spot:
  x::int
  y::int
main:
  s spots=((1,2),(3,4))#[spot,100,split]
  foreach Spot:
    w Spot.x+Spot.y,'\n'     -- 3 and 7
  foreach Spot.x:
    s Spot.x=0
```

`foreach Spot.x:` is the same loop, for when you only need the `x`. `foreach spots.x:` works too, and then it's `spots.x` inside.

## Words typed after the program's name

`main` can take arguments. They're filled in from what's typed after the program's name, so this one runs with `./hello.exe bob 3`:

```elm
main name::[char,50],times::int:
  foreach turn in 0..times 100:
    w "hi ",name,'\n'
```

Numbers and text that weren't typed are `null` and empty, and a word that doesn't fit the type is `err`. A list like `words::[[char,50],20]` takes every word that's left.

## Drawing in a window

```elm
main:
  s screen#[[int,320],200]
  g "colors",320,200
  foreach turn in 0..600:
    foreach y in 0..200:
      foreach x in 0..320:
        c (x+turn)%256,y,128,screen[y][x]
    d screen
```

You can resize it, and F11 makes it fill the whole screen. `d` shows at most 60 pictures a second, so this runs for 10 seconds. Closing the window ends the program.

`h` and `m` are for games. This one moves a square with W, A, S, D or the mouse:

```elm
main:
  s screen#[[int,160],100],x=80,y=50,moveX,moveY#int,up,left,down,right,click#bool
  g "square",160,100
  foreach turn in 0..600:
    h "w",up
    h "a",left
    h "s",down
    h "d",right
    m moveX,moveY,click
    s x=x+moveX/8,y=y+moveY/8
    s:up y=y-1
    s:left x=x-1
    s:down y=y+1
    s:right x=x+1
    s screen=null
    foreach row in 0..8:
      foreach column in 0..8:
        s screen[y+row][x+column]=16777215
    d screen
```

`h` also knows `"left"`, `"right"`, `"up"`, `"down"`, `"space"`, `"shift"`, `"ctrl"`, `"alt"`, `"enter"`, `"tab"`, `"backspace"` and `"escape"`. `m` says how far the mouse moved since the last time you asked. The window holds on to the mouse until you press Escape, and clicking the window takes it back.

## Images and 3D

`readImage` detects PNG, JPEG, GIF and BMP (including 1-bit black and white) by their contents. Its output is the same `[[int]]` that `d` displays, with row zero at the top. The width is `pixels[0].len`, the height is `pixels.len`. Fully transparent pixels become `null`. All other pixels use the RGB color format of `c`, without a separate alpha channel. If the image can't be decoded or either dimension exceeds the array capacity, `ok` is false and `pixels.len` is zero.

```elm
main:
  s pixels#[[int,1024],1024],ok#bool
  readImage "tile.png",pixels,ok
  i ok g "Tile",pixels[0].len,pixels.len
    foreach frame in 0..300:
      d pixels
```

[The rotating texture example](https://github.com/LarzP123/HaltTron/blob/main/examples/texture.halt) takes an optional file path. Run `./haltron.exe examples/texture.halt` then `./examples/texture.exe` for a checkerboard, or `./examples/texture.exe tile.png` to use your own picture.

### Choosing the layout

A point is a `[float,3]` holding x, y, z. Add u, v for a textured vertex (`[float,5]`). You can work directly with those arrays, use your own types, or gather and store one point at a time. The third argument to `vertex3D` and `store3D` is `false` for one row per vertex and `true` for one row per axis.

```elm
main:
  s rows=((1.0,2.0,3.0),(4.0,5.0,6.0))#[[float,3],2],axes#[[float,2],3]
  foreach index in 0..2:
    s point#[float,3]
    vertex3D rows,index,false,point
    store3D axes,index,true,point
  w axes[2][1],'\n'  -- 6
```

### Choosing the steps

The compiler includes the helpers you call and their dependencies. You can skip any step or define your own subroutine with the same name and arguments to replace it, including inside other helpers. The graphics helpers work without a window.

- `sinCos radians,sine,cosine` uses floats. `rotate3D point,axis,radians,result` rotates around x (0), y (1) or z (2). `transform3D point,matrix,result` applies three float rows of four numbers each, with translation in the last column. Both keep UVs and allow the same point as input and output.
- `clipNear a,b,c,nearZ,polygon` clips a camera-space triangle to z at least `nearZ`. Use `[[float,5],4]` for the result. Skip fewer than three vertices. For four, draw corners 0,1,2 and 0,2,3 after projection.
- `project3D point,centerX,centerY,focal,nearZ,result,visible` looks along positive z, with y up. The center and focal length are floats in pixels. A visible point becomes `(centerX+x*focal/z,centerY-y*focal/z,z,u,v)`. A point behind the near plane or at nonpositive z gives an empty result and `false`.
- `weights3D a,b,c,px,py,wa,wb,wc` gives barycentric weights for a screen point. `pixelRange first,second,third,size,low,high` bounds one axis of a triangle to the drawing area, with `high` excluded.
- `sampleTexture image,u,v,color` clamps UVs to 0 through 1, starting at the top left. Replace it for another sampling rule.

### Drawing and mapping

Pass three projected vertices. For depth testing, use a `[[float]]` buffer with at least the screen's dimensions and clear it to `null` each frame. The nearest positive z wins. Pass `null` instead of a buffer to draw in call order. Fully transparent samples leave both buffers alone. Screen capacity is limited to 32768 per axis.

```elm
main:
  s screen#[[int,160],100],depth#[[float,160],100],tile=((16711680,65280),(255,16777215))#[[int,2],2],a=(8.0,8.0,1.0,0.0,0.0),b=(150.0,20.0,4.0,1.0,0.0),c=(25.0,92.0,1.0,0.0,1.0)#[float,5]
  drawTriangle screen,depth,a,b,c,tile,perspective
  w screen[20][20],'\n'
```

- `drawTriangle screen,null,a,b,c,16711680,none` draws solid red. You can omit `,none`.
- `drawTriangle screen,depth,a,b,c,tile,affine` interpolates UVs in screen space.
- `drawTriangle screen,depth,a,b,c,tile,perspective` weights each UV by reciprocal depth before interpolation and divides by the interpolated reciprocal depth.

Those are the two built-in texture formulas. For a custom formula, pass a subroutine name without quotes, as in `drawTriangle screen,depth,a,b,c,tile,offsetUV,(0.1,0.0)`. The compiler binds the name to a checked call when it builds the program. Use an `i` to choose between calls at runtime. The last argument is an optional float array for your own values, defaulting to `(0.0,0.0)`.

```elm
offsetUV a::[float],b::[float],c::[float],wa::float,wb::float,wc::float,params::[float],u::float,v::float:
  perspective a,b,c,wa,wb,wc,params,u,v
  s u=u+params[0],v=v+params[1]
```

The mapper receives the three vertices and their screen weights at the pixel center. It sets `u` and `v`. It can call either built-in formula, compute both coordinates itself, or set a coordinate to `null` to skip a pixel with the default sampler.

## Use it

Haltron runs on 64 bit Windows and makes programs for it. Download [haltron.exe](https://github.com/LarzP123/HaltTron/releases/latest/download/haltron.exe) and put it in the same folder as your code. There's nothing else to install. This builds `hello.exe`, or shows what's wrong and on which line:

```sh
./haltron.exe hello.halt
```

Then run it. Anything after its name goes to `main`:

```sh
./hello.exe
```

`cost` writes a cost report, `hello.cost.html`, instead of the program:

```sh
./haltron.exe hello.halt cost
```

It has the worst case of every subroutine with constants, like `O(5 × rows × columns)` using the names in your code, the bound of each variable, and the max ops, runs and share of each line, colored by share. Every loop and self-call has a limit, so every bound is a hard limit. [Report for the compiler](https://larzp123.github.io/HaltTron/cost.html).

The compiler is written in Haltron and compiles itself. It writes the machine code into an exe, and leaves out every check it can prove isn't needed: for `null` and `err`, for positions outside an array, for growing one, and for a call limit that can't be reached. The lines of a short subroutine go straight into the ones that call it, what stays the same in a loop is worked out once before it, and simple loops do four turns at once.

Calls right after each other run at the same time on different cores if none of them uses something another one changes, and if they're long enough to be worth it:

```elm
  fib n-1,a
  fib n-2,b
```

That's only for subroutines that don't write, read, or use anything else that's shared, and that can't reach their call limit. The answers are the same as one by one.

After changing the compiler, have it replace itself with the next version, and run its tests:

```sh
./haltron.exe haltron.halt
./haltron.exe haltron.test.halt
./haltron.test.exe
```

## Tests

Tests go in their own file with the same name, so the tests for `math.halt` are in `math.test.halt`. If `math.halt` has the `factorial` from the top of this page, this tests it:

```elm
factorialWorks:
  s result#int
  factorial 5,result
  a result=120 "5! should be 120, not ",result
  factorial 0,result
  a result=1 "0! should be 1"
```

Every subroutine in it is a test. It sets up what it needs, and only calls subroutines of `math.halt`. `a` asserts a condition. The file has no main: running it runs every test. If they all pass, it writes nothing. If a condition isn't `true`, it writes the line, the name of the test and the text after the condition:

```
math.test.halt:4: factorialWorks: 5! should be 120, not 24
```

To build the tests and run them:

```sh
./haltron.exe math.test.halt
./math.test.exe
```

`coverage` shows which lines the tests run. The program it makes runs the tests and saves `math.coverage.txt`, a list of lines in the lcov format, with a 1 for the ones that ran and a 0 for the rest:

```sh
./haltron.exe math.test.halt coverage
./math.coverage.exe
```

Coverage also tracks each type and each of its fields. If a test reads or writes `dog.age`, directly or through a routine it runs, both the type and `age` get a 1. Other fields stay at 0 until used. A tuple assignment counts the fields it supplies. Declaring a variable without using it leaves the type uncovered. Included files have their own records. Declarations in test files are excluded.

Run `./haltron.exe docs.test.halt` and `./docs.test.exe` from the repository root to test documentation rendering without overwriting pages. CI runs both suites and uploads both coverage reports.

The compiler's own tests are in [haltron.test.halt](haltron.test.halt). On every pull request, GitHub builds the compiler with the last release, runs them, and sends their coverage to [Codecov](https://app.codecov.io/gh/LarzP123/HaltTron). Its [browser extension](https://docs.codecov.com/docs/the-codecov-browser-extension) shows tested lines in green and the rest in red on GitHub. After a merge it does that again and releases the new `haltron.exe`.

## Docs

[Read the docs](https://larzp123.github.io/HaltTron/). GitHub makes them again from the compiler's code on every merge. To make them yourself:

```sh
mkdir docs
./haltron.exe docs.halt
./docs.exe
./haltron.exe haltron.halt cost
mv haltron.cost.html docs/cost.html
```

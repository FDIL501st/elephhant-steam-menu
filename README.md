# Elephant-steam-menu
This is an elephant custom menu.

This is menu is something I created to launch steam games from my walker.
I don't guarantee for this to work for you, I'm simply sharing the code I used to get it to work for me.

This menu relies of using steam's url protocol to launch games via the command line. 
Command being run to launch the games are:

`steam steam://run/[appid]`

Any launch options you add to the game in steam or specific proton versions do work on my system. Hopefully they work for you as well.

**Note**: the items in the menu are cached. Meaning if you download or remove a game, the menu isn't updated.
A reboot is required. (or restarting the elephant service)

## Example
![steam_menu_example.png](steam_menu_example.png)

## Installation
Copy `steam.lua` -> `.config/elephant/menus/steam.lua`

In `.config/walker/config.toml` add the following lines:
```toml
[providers]
default = [
    # other default providers
  "menus",
]

[[providers.prefixes]]
prefix = "/s"
provider = "menus:steam"
```

You can change the prefix to whatever you want, I use /s. It it what you see in the example.

Just restart you walker service (and maybe the elephant service as well, I forget).
A reboot does the trick as well.

With that, you got your steam games launcher menu like in the example (steam games not included).

## How does this work
The script looks for all files ending in `.acf` inside the `/steamapps/` directory. Inside each .acf file, it will read and get the appid and the app name. The name is what you see, while the appid is used for searching for the game icon and running the steam command to launch the game.

There is also a list of appids to ignore, these are not added to the menu.

## Variables to maybe edit
In steam.lua, there are global variables that you can edit to match your situation.

### `SteamAppInfoLocations`
This is a list of directories where your steam libraries are located. By default this variable has the default steam library location (on my system at least). In my setup, I actually have another ssd that I have mounted that is my main steam library. 
In my version, I have this:
```lua
SteamAppInfoLocations = { Home .. "/.steam/steam/steamapps/", "/mnt/steam_games/SteamLibrary/steamapps/" }
```
The script is able to use multiple steam library directries and display games from all of them.

Important thing to note is that your directory path should end at the `/steamapps/` directory.

### `DefaultGameIcon` and `SteamIconLocation`
`DefaultGameIcon` is the name of the default icon to use if an icon for the game is not found. 

`SteamIconLocation` is the directory where steam places the icons for the games.

The values I found out by using my system as reference. I have no clue if it will work in other distros and desktop enviroments. Hopefully they will, else you will have to figure these two variables. 

The default icon can be seen for 3DMark Demo in the example.

The way I got the game icons was by having steam create a desktop shortcut then deleting it (to keep my desktop clean). It seems steam will save the game icon into your system when it creates a desktop shortcut. A bit inconvient but I haven't found another solution.


### `IgnoreAppID`
This variable is a list of app ids for things to not be shown in the list. For example, Steam Linux Runtime 1.0, 2.0, 3.0, 4.0.

If there are apps you don't want to be shown in your menu, you can add their appid here. You can find the appid using [steamdb](https://steamdb.info/).


## Fastfetch of my system
![fastfetch.png](fastfetch.png)

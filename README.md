<p align="center"><img src="assets/logo.svg" alt="Sorted Sets" width="420"></p>

# Sorted Sets

Shows which items are saved in an equipment set, as a column in Sorted.

An unofficial plugin for the [Sorted](https://www.curseforge.com/wow/addons/sorted) bag addon, not made by
Sorted's author. It adds a Set column: items saved in an equipment set show the set icon. For **WoW: Forever**.

Needs Sorted.

## Install

Get it from [CurseForge](https://www.curseforge.com/wow/addons/sorted-sets). Install Sorted too.

To install it by hand, download the zip from
[GitHub releases](https://github.com/jdrudev/sorted-sets/releases) and copy
the `SortedSets` folder into:

```
World of Warcraft\_forever_\Interface\AddOns\
```

## Using Sorted Sets

- **Turn the column on:** open your bags, right-click a column heading and tick
  **Equipment Set (Set)** under Columns.
- **Read it:** an item saved in a set shows that set's icon. If it's in more than one set,
  a small **+1**, **+2** and so on shows how many more.
- **Sort by it:** click the **Set** heading. Items in a set go to the top, grouped by set.
- Sets are made and saved in Blizzard's equipment manager on the character window.
  The column updates when you save, change or delete a set.
- It works for your other characters' bags too, as Sorted last saw them.

## Tip: a Sets category

Sorted can also group set items on their own, without this plugin. Make a category in Sorted,
add **Tooltip Search** with the text `Equipment Sets`, and move the category before Armor and
Weapons (an item goes in the first category it matches). Then group by **Category**.
After saving a set, type `/reload` so Sorted rereads the tooltips.

## Options

Go to **Options > AddOns > Sorted Sets**. There's nothing to set: the page only says how to turn the column on.

## Is something wrong?

- **No column in the menu?** Check both Sorted and Sorted Sets are on in the AddOns list, then restart the game.
- **Bank items look out of date?** The bank can only be read while it's open. Visit a banker once after changing a set.
- **A question mark instead of the set icon?** The set was saved on another character, or has been deleted.
- Problems with this plugin go to its own GitHub page below, not to Sorted's author.

## Links

- [CurseForge](https://www.curseforge.com/wow/addons/sorted-sets)
- [GitHub](https://github.com/jdrudev/sorted-sets)
- [Report a problem](https://github.com/jdrudev/sorted-sets/issues)
- [Sorted](https://www.curseforge.com/wow/addons/sorted), the bag addon this plugs into

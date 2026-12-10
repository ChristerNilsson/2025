# FairPair

[Try it!](https://christernilsson.github.io/2025/035-FairPair/)

Add the players elo ratings, FIDE ids and names.
Preferably from Web Anmälan

```
1698,,Onni Aikio
1558,,Helge Bergström
1549,,Jonas Hök
1679,,Lars Johansson
1400,,Per Eriksson
1653,,Christer Nilsson
1673,,Per Hamnström
1504,,Thomas Paulin
1706,,Abbas Razavi
1650,,Jouko Liistamo

```

If you are playing double rounds, set GAMES = 2

Enter the result for **white** in the Table list order  

Explanation
```
r1 = round 1

0 = white loss
1 = draw
2 = white win
x = game not played yet
```

# Usage

* Click on other columns, sorts the players

# Differences against other pairing systems

* The elo rating decides. The differences are minimized
* All rounds are paired initially
* All players know when they will meet whom. Like Berger
* Tie breaks are seldom needed

# Mind this

* After starting the tournament, you are only allowed to edit the results
* Always print the Table lists. These are your backups

# Standings

* PR = Performance Rating

# Fairness

Normally the PR order matches the score order.  

Consider winning 50% against  
* A: 1400, 1400 and 3200 => PR = 1591
* B: 1400, 2300 and 2300 => PR = 2116

The average is 2000 for both player A and B.  
But, as PR indicates, winning against 2300 is much harder than winning against 1400  

As elo variation using FairPair is tight, this should not be a problem.  

## Make TRF file

## Teknisk info

Spelare med 100% eller 0% hanteras nu genom att lägga till en virtuell remi mot sig själv.
Detta inträffar bara i sista ronden eftersom tidigare PR ges av sannolikheterna att vinna varje parti.

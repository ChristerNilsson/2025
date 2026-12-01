# ½ • ↑ ↓ ← →

import {Player} from './player.js'
import {FairPair} from './fairpair.js'
import {performance} from './rating.js'
import {echo,global,range,settings} from './global.js'
import {initialize, init, clear} from './initialization.js'
import {render, tag} from './fasthtml.js'

button = tag "button"
div = tag "div"
header = tag "header"
h3 = tag "h3"
span = tag "span"
table = tag "table"
thead = tag "thead"
th = tag "th" 
tbody = tag "tbody"
tr = tag "tr" 
td = tag "td"

ALFABET = '1234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890' # 100

BYE = "BYE"

KEYS = 
	'ABC' : "? GAP A B C GAP ArrowLeft ArrowRight GAP I K".split ' '
	'A' : "# N E P S R GAP J L".split ' '
	'B' : "ArrowUp ArrowDown GAP - 0 _ 1 + Delete".split ' '
	'C' : "T".split ' '
 
TOOLTIPS =  
	'?' : "Help"
	'A' : "Standings"
	'B' : "Tables"
	'C' : "Names"
	'ArrowLeft' : "Previous Round" 
	'J' : "Fewer PR decimals"
	'L' : "More PR decimals"
	'ArrowRight' : "Next Round"
	'I' : "Fewer Groups" 
	'K' : "More Groups" 
	'ArrowUp' : "Previous Table"
	'-' : "White unplayed loss"
	'0' : "White Loss"
	'_' : "Draw"
	'1' : "White Win"
	'+' : "White unplayed win"
	'Delete' : "Remove Result"
	'ArrowDown' : "Next Table"
	'#' : "Sort on id"
	'N' : "Sort on Name" 
	'E' : "Sort on Elo"
	'P' : "Sort on Point"
	'S' : "Sort on Score"
	'R' : "Sort on PR"
	'T' : "Create ELO Report (TRF)" 

## F U N K T I O N E R ##

addBord = (bord,res,c0,c1) ->
	vit = global.players[c0].name
	svart = global.players[c1].name
	vit_elo = global.players[c0].elo
	svart_elo = global.players[c1].elo
	color = if bord == global.currTable then 'yellow' else 'white'

	f = ->
		global.currTable = bord
		setCursor()

	tr click: f,
		td bord + settings.ONE
		td {style:"text-align:left"}, vit
		td {style:"text-align:left"}, vit_elo
		td {style:"text-align:center; background-color:#{color}"}, prettyResult res
		td {style:"text-align:left"}, svart_elo
		td {style:"text-align:left"}, svart

changeGroupSize = (key,letter) ->
	if key == 'I' and settings[letter] > 1 then settings[letter]--
	if key == 'K' 
		if letter == 'B'
			echo settings.B, tableCount(), settings.B < tableCount()
			if settings.B < tableCount() then settings[letter]++
		else
			settings[letter]++
	if key in ['I', 'K']
		if letter == 'A' then showPlayers()
		if letter == 'B' then showTables()
		if letter == 'C' then showNames()

changeRound = (delta) -> # byt rond och uppdatera bordslistan
	global.currRound = (global.currRound + delta) %% global.rounds.length
	global.currTable = 0
	
	setScreen global.currScreen

changeTable = (delta) -> global.currTable = (global.currTable + delta) %% tableCount()

convert = (input,a,b) -> # byt alla tecken i input som finns i a mot tecken med samma index i b
	if input in a then b[a.indexOf input] else input # a och b är strängar

createSortEvents = -> # Spelarlistan sorteras beroende på vilken kolumn man klickar på. # Name Elo P eller PR

	ths = document.querySelectorAll '#players th'

	for _th in ths
		do (_th) ->
			_th.addEventListener 'click', (event) ->
				key = _th.textContent

				for i in range settings.ROUNDS
					if key == "#{i + 1}"
						global.currRound = i
						setScreen 'A'
						setCursor()

				if key == '#'    then global.currSort = '#'
				if key == 'Name' then global.currSort = 'N'
				if key == 'Elo'  then global.currSort = 'E'
				if key == 'P'    then global.currSort = 'P'
				if key == 'PR'   then global.currSort = 'R'
				if key == 'S'    then global.currSort = 'S'

				if key in ['#','Name','Elo','P','PR','S']
					setScreen 'A'
					setCursor()

createTRF = () ->
	one = settings.ONE
	echo global.longs

	lines = []
	lines.push "012 #{settings.TITLE}"
	lines.push "022 #{settings.CITY}"
	lines.push "032 #{settings.FED}"
	lines.push "092 swiss" # för att kunna visa korsvis i Swiss Manager
	lines.push "102 #{settings.ARB}"
	lines.push "122 " + "134"[settings.SPEED]

	lines.push "DDD SSSS sTTT NNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN RRRR FFF IIIIIIIIIII BBBB/BB/BB PPPP RRRR  1111 1 1  2222 2 2  3333 3 3  4444 4 4  5555 5 5  6666 6 6  7777 7 7  8888 8 8  9999 9 9"
	for i in range global.players.length		
		p = global.players[i]
		if p.name == 'BYE' then continue
		games = global.longs[i]
		s = "001 " 
		s += _.padStart p.id + one,4 
		s += " #{p.sex}"
		s += "#{p.title}"
		s += " " + _.padEnd p.name.slice(0,33),33
		s += " " + _.padStart p.elo,4
		s += " " + p.federation
		s += _.padStart p.fideid,12

		# s += " #{p.born}/00/00           "
		s += "                      "

		for [z,opp,col,res] in games
			if opp == global.frirond or res == 'x'
				s += "          "
			else
				s += " #{_.padStart(opp + one,4)}"
				s += " #{col}"
				s += " #{convert res, ['x','0','1','2', '-', '+'], [' ','0','=','1', '-', '+']} "
		lines.push s
	downloadFile "#{nowStr()} #{settings.TITLE}.trf", lines.join '\n'

# Skapar och laddar ner en fil (text/JSON/CSV/…)
downloadFile = (filename, content, mime = 'text/plain') ->
	blob = new Blob [content], { type: mime }
	url  = URL.createObjectURL blob
	a    = document.createElement 'a'
	a.href = url
	a.download = filename

	# Safari/ios gillar att länken finns i DOM
	document.body.appendChild a
	a.click()
	a.remove()

	# Städa upp objekt-URLen
	setTimeout (-> URL.revokeObjectURL url), 0

export expand = (games, rounds) -> # make a double round from a single round
	result = []
	for round in rounds
		result.push ([w,b] for [w,b] in round)
		if games == 2 then result.push ([b,w] for [w,b] in round)
	return result

# export findNumberOfDecimals = (lst) -> # leta upp minsta antal decimaler som krävs för unikhet i listan
# 	best = 0
# 	for i in range 6
# 		unik = _.uniq (item.toFixed(i) for item in lst)
# 		if unik.length > best then [best,ibest] = [unik.length,i]
# 	ibest

handleKey = (key) ->

	if key.length == 1 then key = key.toUpperCase()
	if key == '?' then showHelp()

	if key == 'ArrowLeft'  then changeRound -1
	if key == 'ArrowRight' then changeRound +1
	if key == 'ArrowUp'   and global.currScreen == 'B' then changeTable -1
	if key == 'ArrowDown' and global.currScreen == 'B' then changeTable +1

	del = 'Delete'
	if key == del and global.currScreen == 'B' then setResult key, 'x' # "  -  "
	if key == '0' and global.currScreen == 'B' then setResult key, '0' # "0 - 1"
	if key in ' _' and global.currScreen == 'B' then setResult key, '1' # "½ - ½"
	if key == '1' and global.currScreen == 'B' then setResult key, '2' # "1 - 0"
	if key == '-' and global.currScreen == 'B' then setResult key, '-' # 0 w 1
	if key == '+' and global.currScreen == 'B' then setResult key, '+' # 1 w 0

	if key == 'J' and global.currScreen == 'A' then setDecimals -1
	if key == 'L' and global.currScreen == 'A' then setDecimals +1

	if key == 'X' then showMatrix()
	if key == 'Y' then echo 'Dump', global
	
	if key == 'T' then createTRF()

	if global.currScreen == 'A' and key in '#NEPRS' # then handleKey key
		global.currSort = key
		setScreen 'A'

	if global.currScreen == 'A' then changeGroupSize key,'A'
	if global.currScreen == 'B' then changeGroupSize key,'B'
	if global.currScreen == 'C' then changeGroupSize key,'C'

	if key == 'A' then setScreen 'A'
	if key == 'B' then setScreen 'B'
	if key == 'C' then setScreen 'C'

	setCursor() # global.currRound, global.currTable

export longForm = (rounds, results) -> # produces the long form for ONE round (spelarlistan). If there is a BYE, put it last in the list
	result = []
	for i in range rounds.length
		[w,b] = rounds[i]
		res = results[i]
		result.push [w,b,'w',res]
		result.push [b,w,'b',other res]

	result.sort (a,b) -> a[0] - b[0]
	result

saveTournament = ->
	players = ({name, elo, fideid} for {name, elo, fideid} in global.players when name != BYE)
	pairings = for round, r in global.rounds
		white: (w for [w, b] in round)
		black: (b for [w, b] in round)
		results: global.results[r].join('')

	data =
		settings: settings
		players: players
		pairings: pairings
		currRound: global.currRound
		currSort: global.currSort
	json = JSON.stringify data, null, 2
	json = json.replace /^( +"(?:white|black)": )\[\n([ \d,\n]+)\n +\]/gm, (match, key, values) ->
		"#{key}[#{values.trim().replace(/\s+/g, ' ')}]"
	downloadFile "#{nowStr()} #{settings.TITLE or 'FairPair'}.json", json, 'application/json'

myChunk = (items, groups) ->
	n = items.length
	size = n // groups
	if n % groups > 0 then size++
	_.chunk items,size

nowStr = ->
	pad = (n) -> String(n).padStart 2, '0'
	d  = new Date()
	y  = d.getFullYear()
	m  = pad d.getMonth() + 1
	day = pad d.getDate()
	h  = pad d.getHours()
	min = pad d.getMinutes()
	"#{y}-#{m}-#{day} #{h}-#{min}"

export other = (input) -> convert input, "012x-+","210x+-"

export prettyResult = (ch) -> # översätt interna resultat till externa
	if ch == 'x' then return "-"
	if ch == '0' then return "0 - 1"
	if ch == '1' then return "½ - ½"
	if ch == '2' then return "1 - 0"
	if ch == '-' then return "0 w 1"
	if ch == '+' then return "1 w 0"

setByeResults = ->
	if global.frirond == null then return
	for r in range global.rounds.length
		round = global.rounds[r]
		for t in range round.length
			[w,b] = round[t]
			if w == global.frirond then global.results[r][t] = '0'
			if b == global.frirond then global.results[r][t] = '2'

setCursor = -> # Den gula bakgrunden uppdateras beroende på piltangenterna
	if global.currScreen == 'A'
		ths = document.querySelectorAll '#players th'
		for _th,index in ths
			echo global.currSort, _th.innerText
			highlite = false
			if index == global.currRound + 3 then highlite = true 

			if global.currSort == '#' and _th.innerText == '#'    then highlite = true
			if global.currSort == 'N' and _th.innerText == 'Name' then highlite = true
			if global.currSort == 'E' and _th.innerText == 'Elo'  then highlite = true
			if global.currSort == 'P' and _th.innerText == 'P'    then highlite = true
			if global.currSort == 'R' and _th.innerText == 'PR'   then highlite = true
			if global.currSort == 'S' and _th.innerText == 'S'    then highlite = true

			if highlite
				bgColor = 'yellow'
				color = 'black'
			else
				bgColor = '2f4f6f'
				color = 'white'
			_th.style = "background-color:#{bgColor}; color:#{color};"

	if global.currScreen == 'B'
		trs = document.querySelectorAll '#tables tbody tr'
		for _tr,index in trs
			color = if index == global.currTable + 0 then 'yellow' else 'white'
			_tr.children[5-2].style = "background-color:#{color}"

setDecimals = (delta) ->
	decimals = settings.DECIMALS + delta
	if 0 <= decimals <= 6 then settings.DECIMALS = decimals
	showPlayers()

setMenuZone = (key,zone) ->
	for key in KEYS[key]
		skey = switch key
			when 'ArrowLeft' then skey = '←'
			when 'ArrowRight' then skey = '→'
			when 'ArrowUp' then skey = '↑'
			when 'ArrowDown' then skey = '↓'
			when 'Delete' then skey = 'Del'
			else key
		if key == 'GAP'
			zone.appendChild span {style: "display: inline-block; width: 0.5rem;"}
		else
			# echo 'xxx',key,global.currSort
			if key == global.currScreen or key == global.currSort
				zone.appendChild span {class: 'pseudo-btn'}, skey
			else
				btn = button {title: TOOLTIPS[key]}, skey
				zone.appendChild btn
				do (key) ->
					btn.addEventListener 'click', () -> handleKey key
			if key == '_' and btn?
				btn.style = "color: transparent"
				key = ' '

setResult = (key, res) -> # Uppdatera results samt gui:t.
	old = global.results[global.currRound][global.currTable]
	[w,b] = global.rounds[global.currRound][global.currTable]
	if global.frirond and (w==global.frirond or b==global.frirond) then return

	cell = old + res # transition, 16 possibilities

	if cell in 'xx 00 11 22 -- ++'.split ' ' # lyckad kontrollinmatning, gå till nästa bord
		global.currTable = (global.currTable + 1) %% tableCount()
		return

	if cell in '01 02 10 12 20 21 0- 0+ 1- 1+ 2- 2+ -0 -1 -2 -+ +0 +1 +2 +-'.split ' '
		return # inmatning stämmer ej, lämna

	# uppdatera och gå till nästa bord
	global.results[global.currRound][global.currTable] = res

	updateLongs()

	# Uppdatera GUI för tables kirurgiskt
	trs = document.querySelectorAll '#tables tbody tr'
	_tr = trs[global.currTable] # Ska vara NOLL!
	tr5 = _tr.children[5-2]

	tr5.textContent = prettyResult res
	global.currTable = (global.currTable + 1) %% tableCount()

setScreen = (letter) ->
	global.currScreen = letter

	if letter == 'A' then showPlayers()
	if letter == 'B' then showTables()
	if letter == 'C' then showNames()

	if letter == 'A' then _header = "Standings for " + settings.TITLE
	if letter == 'B' then _header = "Tables round #{global.currRound + settings.ONE} for #{settings.TITLE}"
	if letter == 'C' then _header = "Names round #{global.currRound + settings.ONE}"

	result = div {},
		header {class: "menu no-print", style: "position:fixed"},
			leftZone  = div {class: 'zone left'}
			div {class: "no-print", style: "height:1px;"}
			rightZone = div {class: 'zone right'}	
		h3 _header

	document.getElementById('players').style.display = if letter == 'A' then 'flex' else 'none'
	document.getElementById('tables').style.display  = if letter == 'B' then 'flex' else 'none'
	document.getElementById('names').style.display   = if letter == 'C' then 'flex' else 'none'

	setMenuZone "ABC", leftZone
	leftZone.append button onclick: saveTournament, 'Save JSON'
	setMenuZone letter, rightZone

	document.getElementById('hdr').replaceChildren result

showHelp = -> window.open "help.html","_self"

showMatrix = -> # Visa matrisen Alla mot alla. Dot betyder: inget möte

	lines = []

	SPACING = ' '
	n = global.players.length
	if n > ALFABET.length then n = ALFABET.length
	if global.frirond then n -= 1

	lines.push '    ' + (ALFABET[i] for i in range n).join SPACING
	matrix = (Array(n).fill('•') for i in range n)
	for i in range n
		matrix[i][i] = ' '
	for round, r in global.rounds by settings.GAMES
		for [w,b] in round when w < n and b < n
			matrix[w][b] = matrix[b][w] = '123456789abcdefghijklmnopqrstuvwxyzåäö'[r // settings.GAMES]
	for i in range n
		line = matrix[i]
		lines.push ALFABET[i] + '   ' + line.join(SPACING) + '   ' + global.players[i].elo  # + ' ' + Math.round global.players[i].summa

	totalGap = 0
	pairCount = 0
	for round in global.rounds by settings.GAMES
		for [w,b] in round
			white = global.players[w]
			black = global.players[b]
			continue if white.name == BYE or black.name == BYE
			totalGap += Math.abs white.elo - black.elo
			pairCount += 1

	averageGap = if pairCount then (totalGap / pairCount).toFixed(2) else 'N/A'
	lines.push '', "average(elo-gap) = #{averageGap}"
	content = lines.join "\n"

	downloadFile 'matrix.txt', content

showNames = ->
	persons = []
	for [w,b],i in global.rounds[global.currRound]
		pw = [global.players[w].name, "#{i + settings.ONE} • W"]
		pb = [global.players[b].name, "#{i + settings.ONE} • B"]
		if pw[0] == BYE 
			pb[1] = BYE
			persons.push pb
		else if pb[0] == BYE
			pw[1] = BYE
			persons.push pw
		else
			persons.push pw
			persons.push pb

	persons.sort()

	groups = myChunk persons,settings.C

	tables = groups.map (group) ->
		table {class:'group'},
			thead {},
				tr {},
					th "Name"
					th "Table"
			tbody {},
				group.map (p) ->
					tr {},
						td {style: "text-align:left"}, p[0]
						td {style: "text-align:center"}, p[1]

	container = document.getElementById 'names'
	render container, tables

showPlayers = -> # Visa spelarlistan.

	for player,i in global.players
		player.update_P_and_PR global.longs,i

	sortedPlayers = _.clone global.players

	# Tag bort BYE om den finns.
	if global.frirond != null then memory = _.first _.remove sortedPlayers, (item) -> item.name == BYE

	sortedPlayers.sort (a, b) =>
		echo global.currSort
		if global.currSort == '#' then return a.id - b.id
		if global.currSort == 'N' then return a.name.localeCompare b.name, "sv"
		if global.currSort == 'E' then return b.elo - a.elo
		if global.currSort == 'P' then return b.P - a.P 
		if global.currSort == 'R' then return b.PR - a.PR
		if global.currSort == 'S'
			if b.score == a.score then return b.avg - a.avg else return b.score - a.score

	groups = myChunk sortedPlayers, settings.A
	# if _.last(groups).length == 1 and _.last(groups)[0].name == BYE then groups.pop()
	container = document.getElementById 'players'
	# container.className = 'groups'

	tables = groups.map (group) =>
		table {class:'group'},
			thead {},
				th {class: 'clickableCols'}, "#"
				th {class: 'clickableCols'}, "Name"
				th {class: 'clickableCols'}, "Elo"
				for i in range global.rounds.length
					th {class: 'clickableCols'}, "#{i + settings.ONE}"
				th {class: 'clickableCols'}, "P"
				th "n"
				th {class: 'clickableCols'}, "S"
				th "avg"
				th {class: 'clickableCols'}, "PR"
			tbody {},
				group.map (player) =>
					long = global.longs[player.id]
					n = player.elos.length
					if player.name == BYE then return null

					tr {style:"height: 28px"}, # 27 ger ojämna höjder
						td player.id + settings.ONE
						td {style:"text-align:left"}, player.name # .slice 0,20
						td player.elo

						for [w,b,color,result] in long
							opponent = if w == player.id then b else w
							result = convert result, ['x','0','1','2','+','-'], [' ','0','½','1','1w','0w']
							if opponent == global.frirond then result = 'F' # ½
							attr = if color == 'w' then "right:0px;" else "left:0px;"
							td {style: "position:relative;"},
								div {style: "position:absolute; top:0px; font-size:0.7em;" + attr}, settings.ONE + opponent
								div {style: "position:relative; font-size:1.1em; top:6px"}, result

						for i in range long.length, global.rounds.length
							td {style:"text-align:left"}

						td {style:"text-align:right"}, player.P.toFixed 1
						td {style:"text-align:center"}, n
						td {style:"text-align:right"}, if n > 0 then (player.P / n).toFixed 3 else ""
						td {style:"text-align:right"}, if n > 0 then player.avg.toFixed 1 else ""
						td {style:"text-align:right"}, if n > 0 then player.PR.toFixed settings.DECIMALS else ""

	render container, tables

	createSortEvents()

showTables = -> # Visa bordslistan
	if global.rounds.length == 0 then return
	round = global.rounds[global.currRound]

	groups = myChunk round, settings.B

	container = document.getElementById 'tables'
	# container.className = 'groups'

	offset = 0
	tables = groups.map (group) ->
		tabell = table {class:'group clickableRows'},
			thead {},
				th "Table"
				th "White"
				th "Elo"
				th "Result"
				th "Elo"
				th "Black"
			tbody {},
				group.map ([w,b],iTable) ->
					addBord offset + iTable, global.results[global.currRound][offset + iTable], w,b
		offset += group.length #settings.B
		tabell

	render container, tables

tableCount = -> global.players.length // 2 # Beräkna antal bord

updateLongs = -> # Uppdaterar longs utifrån rounds och results
	global.longs = (longForm global.rounds[r],global.results[r] for r in range global.rounds.length)
	global.longs = _.zip ...global.longs # transponerar matrisen

openTournament = (data, create = false) ->
	valid = (condition) ->
		throw new Error 'Invalid FairPair tournament.' unless condition

	{settings: saved, players, pairings, currRound = 0, currSort = '#'} = data
	valid saved? and Array.isArray(players) and players.length >= 4
	for key in ['TITLE', 'CITY', 'FED', 'ARB']
		valid typeof saved[key] == 'string'
	for key, max of {GAMES: 2, ROUNDS: players.length + (players.length % 2) - 1, SPEED: 2}
		min = if key == 'SPEED' then 0 else 1
		valid Number.isInteger(saved[key]) and min <= saved[key] <= max

	for player in players
		valid player? and typeof player.name == 'string' and player.name.trim() and player.name != BYE
		valid typeof player.elo == 'string' and /^\d{1,4}$/.test(player.elo)
		valid typeof player.fideid == 'string' and /^\d*$/.test(player.fideid)

	roundCount = saved.ROUNDS * saved.GAMES
	boardCount = Math.ceil(players.length / 2)
	valid Number.isInteger(currRound) and 0 <= currRound < roundCount
	valid currSort in ['#', 'N', 'E', 'P', 'R', 'S']
	unless create
		valid Array.isArray(pairings) and pairings.length == roundCount
		savedRounds = for pairing in pairings
			valid pairing?
			{white, black, results} = pairing
			valid Array.isArray(white) and Array.isArray(black)
			valid white.length == boardCount and black.length == boardCount
			valid typeof results == 'string' and results.length == boardCount and /^[x012+-]+$/.test(results)
			seen = new Set()
			for index in white.concat black
				valid Number.isInteger(index) and 0 <= index < 2 * boardCount and not seen.has(index)
				seen.add index
			([w, black[i]] for w, i in white)
		savedResults = (pairing.results.split('') for pairing in pairings)

	for key, max of {ONE: 1, SORT: 1, DECIMALS: 6, A: players.length, B: boardCount, C: boardCount} when saved[key]?
		min = if key in ['A', 'B', 'C'] then 1 else 0
		valid Number.isInteger(saved[key]) and min <= saved[key] <= max
	for key in ['TITLE', 'CITY', 'FED', 'ARB', 'GAMES', 'ROUNDS', 'SPEED', 'ONE', 'SORT', 'DECIMALS', 'A', 'B', 'C'] when saved[key]?
		settings[key] = saved[key]

	players = players.slice()
	if create and settings.SORT == 1
		players.sort (a, b) ->
			key = (p) -> "#{p.elo.padStart(4, '0')}|#{p.name}|#{p.fideid}"
			if key(a) < key(b) then 1 else if key(a) > key(b) then -1 else 0
	global.players = (new Player(i, p.name, p.elo, p.fideid) for p, i in players)

	global.frirond = null
	if players.length % 2 == 1
		global.frirond = players.length
		global.players.push new Player players.length, BYE, '0000', '0'

	global.currRound = currRound
	global.currSort = currSort
	global.rounds = savedRounds ? expand(settings.GAMES, new FairPair(global.players, settings).rounds)
	global.results = savedResults ? (Array(boardCount).fill('x') for r in range roundCount)
	setByeResults()
	updateLongs()
	setScreen 'A'
	setCursor()
	document.title = settings.TITLE

	document.addEventListener 'keydown', (event) -> # Hanterar alla tangenttryckningar
		return if event.ctrlKey or event.metaKey or event.altKey # förhindrar att ctrl p sorterar på poäng
		if event.key in ['ArrowDown','ArrowUp',' '] then event.preventDefault()
		handleKey event.key

		# tvinga bordet att synas
		if global.currScreen == 'B'
			rad = document.querySelectorAll("#tables table tr")[global.currTable]
			rad.scrollIntoView { behavior: "smooth", block: "center" }

showSetup = (message = '') ->
	panel = initialize()
	picker = tag('input') type:'file', accept:'.json,application/json', 'aria-label':'Open tournament JSON'
	status = div role:'status', message
	panel.prepend div({}, tag('label')({}, 'Open tournament JSON ', picker), status)

	open = (data, create = false) ->
		openTournament data, create
		panel.remove()

	picker.addEventListener 'change', ->
		file = picker.files[0]
		return unless file?
		picker.disabled = true
		try
			content = await file.text()
			open JSON.parse(content)
		catch
			status.textContent = 'Could not open the tournament JSON file.'
			picker.value = ''
		finally
			picker.disabled = false

	document.getElementById("clear").addEventListener "click", clear
	document.getElementById("help").addEventListener "click", showHelp
	document.getElementById("continue").addEventListener "click", ->
		return if picker.disabled
		data = init()
		return unless data?
		try
			open data, true
			saveTournament()
		catch
			status.textContent = 'Could not create the tournament.'

main = ->
	if window.location.search or window.location.hash
		window.history.replaceState window.history.state, '', window.location.pathname
	showSetup()

main()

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
					history.replaceState {}, "", makeURL() # för att slippa omladdning av sidan
					setScreen 'A'
					setCursor()

createTRF = () ->
	# Om man vill utöka med fler fält i TRF-filen, t ex FED, BYEAR och SEX, så måste
	# man ändra i fide.py så att shard-filerna utökas med dessa fält.
	# Dessa läses in precis innan TRF-filen skapas och behöver inte finnas i urlen.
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

	# if key in ' _' or key in 'Delete 0 1 + - # N E P R ArrowLeft ArrowRight'.split ' '
	if key == 'A' #in ' _' or key in 'Delete 0 1 + - # N E P R ArrowLeft ArrowRight'.split ' '
		history.replaceState {}, "", makeURL() # för att slippa omladdning av sidan

export longForm = (rounds, results) -> # produces the long form for ONE round (spelarlistan). If there is a BYE, put it last in the list
	result = []
	for i in range rounds.length
		[w,b] = rounds[i]
		res = results[i]
		result.push [w,b,'w',res]
		result.push [b,w,'b',other res]

	result.sort (a,b) -> a[0] - b[0]
	result

makeFairPair = -> # lotta en hel fairpair-turnering
	global.fairpair = new FairPair global.players, settings
	global.fairpair.rounds

export makeURL = ->
	url = "./"

	url += "?TITLE=#{settings.TITLE}"
	url += "&CITY=#{settings.CITY}"
	url += "&FED=#{settings.FED}"
	url += "&ARB=#{settings.ARB}"

	url += "&GAMES=#{settings.GAMES}"
	url += "&ROUNDS=#{settings.ROUNDS}"
	url += "&currSort=#{global.currSort}".replace '#', '%23'
	url += "&currRound=#{global.currRound}"
	url += "&ONE=#{settings.ONE}"
	url += "&A=#{settings.A}"
	url += "&B=#{settings.B}"
	url += "&C=#{settings.C}"
	url += "&SPEED=#{settings.SPEED}"

	for player in global.players when player.name != BYE
		url += "&p=#{player}"

	for r in range global.rounds.length
		echo global.results[r]
		s = global.results[r].join ''
		s = _.trimEnd s, 'x'
		s = s.replace "+", "%2B" # plus översätts till mellanslag vid inläsning av parametrarna
		if s != '' then url += "&r#{r+1}=#{s}"

	url = url.replaceAll ' ', '+'
	url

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

parseURL = -> 
	params = new URLSearchParams window.location.search

	settings.TITLE = safeGet params, "TITLE"

	settings.CITY = safeGet params, "CITY"
	settings.FED = safeGet params, "FED"
	settings.ARB = safeGet params, "ARB"

	settings.GAMES = parseInt safeGet params, "GAMES", "1"
	global.currSort = safeGet params, "currSort", "#"
	global.currRound = parseInt safeGet params, "currRound", "0"

	settings.ONE = parseInt safeGet params, "ONE", "1"

	settings.A = parseInt safeGet params, "A", "1"
	settings.B = parseInt safeGet params, "B", "1"
	settings.C = parseInt safeGet params, "C", "1"
	settings.SPEED = parseInt safeGet params, "SPEED", "0"

	global.players = []
	persons = params.getAll "p"

	echo persons

	if settings.SORT == 1 then persons.sort().reverse()

	for person in persons #.slice 0, settings.P
		[elo,name,fideid="0"] = person.split "|"
		if name == BYE then continue

		global.players.push new Player global.players.length, name, elo, fideid

	if global.players.length % 2 == 1
		global.frirond = global.players.length
		global.players.push new Player global.players.length, BYE, "0000", "0"
	else
		global.frirond = null

	settings.ROUNDS = parseInt safeGet params, "ROUNDS", "#{global.players.length-1}"

	# initialisera rounds med 'x' i alla celler
	n = global.players.length
	if global.frirond then n -= 2
	n //= 2
	global.rounds = []
	for i in range settings.GAMES * settings.ROUNDS
		global.rounds.push new Array(n).fill 'x'

	readResults params

export prettyResult = (ch) -> # översätt interna resultat till externa
	if ch == 'x' then return "-"
	if ch == '0' then return "0 - 1"
	if ch == '1' then return "½ - ½"
	if ch == '2' then return "1 - 0"
	if ch == '-' then return "0 w 1"
	if ch == '+' then return "1 w 0"

readResults = (params) -> # Resultaten läses från urlen
	global.results = []
	n = global.players.length
	if global.frirond then n -= 2
	n //= 2
	
	for r in range settings.GAMES * settings.ROUNDS
		result = safeGet params, "r#{r+1}", new Array(n).fill "x"
		echo result
		arr = []
		for ch in result 
			if ch=='0' then arr.push '0'
			if ch=='1' then arr.push '1'
			if ch=='2' then arr.push '2'
			if ch=='x' then arr.push 'x'
			if ch=='+' then arr.push '+'
			if ch=='-' then arr.push '-'
		global.results.push arr


safeGet = (params,key,standard="") -> # Hämta parametern given av key från urlen
	if params.get key then return params.get(key).trim()
	if params.get ' ' + key then return params.get(' ' + key).trim()
	standard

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
	setMenuZone letter, rightZone

	document.getElementById('hdr').replaceChildren result

showHelp = -> window.open "help.html","_self"

showInfo = (message) -> # Visa helpText på skärmen
	pre = document.getElementById 'info'
	pre.className = "help"
	pre.innerHTML = message

showMatrix = -> # Visa matrisen Alla mot alla. Dot betyder: inget möte

	lines = []

	SPACING = ' '
	n = global.players.length
	if n > ALFABET.length then n = ALFABET.length
	if global.frirond then n -= 1

	lines.push '    ' + (ALFABET[i] for i in range n).join SPACING
	for i in range n
		line = global.fairpair.matrix[i].slice 0,n
		lines.push ALFABET[i] + '   ' + line.join(SPACING) + '   ' + global.players[i].elo  # + ' ' + Math.round global.players[i].summa

	totalGap = 0
	pairCount = 0
	for round in global.fairpair.rounds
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

main = -> # Hämta urlen i första hand, textarean i andra hand.
	params = new URLSearchParams window.location.search

	if params.size == 0 
		initialization = initialize() # new
		document.getElementById("clear").addEventListener "click", clear
		document.getElementById("help").addEventListener "click", showHelp
		document.getElementById("continue").addEventListener "click", init
		return
	parseURL()
	if global.players.length < 4
		showInfo "You must have four or more players!"
		return

	fairpairFlag = settings.ROUNDS <= global.players.length - 1 # // 2
	global.rounds = makeFairPair()
	global.rounds = expand settings.GAMES, global.rounds

	for i in range settings.ROUNDS
		global.results.push Array(tableCount()).fill 'x'
	readResults params
	setByeResults()
	updateLongs()
	setScreen 'A'
	setCursor() # global.currRound,global.currTable
	document.title = settings.TITLE
	document.addEventListener 'keydown', (event) -> # Hanterar alla tangenttryckningar
		return if event.ctrlKey or event.metaKey or event.altKey # förhindrar att ctrl p sorterar på poäng
		if event.key in ['ArrowDown','ArrowUp',' '] then event.preventDefault()
		handleKey event.key

		# tvinga bordet att synas
		if global.currScreen == 'B'
			rad = document.querySelectorAll("#tables table tr")[global.currTable]
			rad.scrollIntoView { behavior: "smooth", block: "center" }

main()

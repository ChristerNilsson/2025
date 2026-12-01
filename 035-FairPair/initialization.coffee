import {range} from './global.js'
import {tag} from './fasthtml.js'

div = tag "div"
input = tag "input"
select = tag "select"
option = tag "option"
label = tag "label"
button = tag "button"

textarea = tag "textarea"

title = null
city = null
fed = null
arb = null
speed = null 
rounds = null 
double = null
players = null 
playerCount = null
 
readPlayers = ->
	rows = []
	firstRow = true
	for line, index in players.value.split /\r?\n/ when line.trim()
		columns = line.split('\t').map (column) -> column.trim()
		isHeader = firstRow and columns.join('\t').toLowerCase() == 'elo\tfide-id\tnamn'
		firstRow = false
		continue if isHeader
		[elo, fideid, name] = columns
		unless columns.length == 3 and /^\d{1,4}$/.test(elo) and /^\d*$/.test(fideid) and name
			return {rows, error: "Line #{index + 1}: enter ELO, FIDE id and name, separated by tabs."}
		rows.push {elo, fideid, name}
	{rows}

updateCount = ->
	{rows, error} = readPlayers()
	playerCount.textContent = error ? "#{rows.length} players"

export clear = ->
	players.value = ""
	updateCount()

export initialize = ->

	app = document.getElementById "app"
	app.style.display = "flex"
	app.style.flexDirection = "column"
	app.style.alignItems = "left"
	app.style.textAlign = "center"

	result = div class:'panel',
		div {},
			title = input placeholder:'Title', style: "width:286px"
		city = input placeholder:'City', style: "width:244px"
		fed = input placeholder:'Fed', value:"SWE", style:"width:30px"
		div {},
			arb = input placeholder:'Arbiter', style: "width:286px"
		div {},
			speed = select {},
				option "Classic"
				option "Rapid"
				option "Blitz"
			rounds = select {},
				option "#{r} rounds" for r in range 39
			double = select {},
				option "single round"
				option "double round"
		div {},
			label 'for':'player-list', 'ELO, FIDE id (optional) and name (tab-separated)'
		div {},
			players = textarea id:'player-list', rows:20, cols:48, wrap:'off', style:'max-width:100%'
		div {},
			playerCount = label role:'status', '0 players'

		div class:'bar',
			btnClear = button id:'clear',    'Clear'
			btnHelp = button id:'help',     'Help'
			btnContinue = button id:'continue', 'Continue'

	players.addEventListener 'input', updateCount
	rounds.selectedIndex = 8
	double.selectedIndex = 0

	app.prepend result
	result

export init = -> # läs initiala uppgifter om turneringen

	if title.value == null then return
	if city.value == null then return
	if fed.value == null then return
	if arb.value == null then return
	{rows, error} = readPlayers()
	if error or rows.length < 4
		playerCount.textContent = error ? "Enter at least four players."
		players.focus()
		return

	maxRounds = if rows.length % 2 == 0 then rows.length - 1 else rows.length
	if rounds.selectedIndex < 1 or rounds.selectedIndex > maxRounds
		playerCount.textContent = "Choose between 1 and #{maxRounds} rounds for #{rows.length} players."
		rounds.focus()
		return

	tournamentSettings =
		TITLE: title.value
		CITY: city.value
		FED: fed.value
		ARB: arb.value
		GAMES: double.selectedIndex + 1
		ROUNDS: rounds.selectedIndex
		SPEED: speed.selectedIndex

	{settings: tournamentSettings, players: rows}

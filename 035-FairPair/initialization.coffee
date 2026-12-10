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
		isHeader = firstRow and /^elo\s*([,;\t])\s*fide-id\s*\1\s*namn$/i.test(line.trim())
		firstRow = false
		continue if isHeader
		match = /^\s*(\d{0,4}) *([,;\t]) *(\d*) *\2(.*)$/.exec line
		unless match
			return {rows, error: "Line #{index + 1}: enter Elo, FIDE id and name, separated by commas, semicolons or tabs."}
		[, elo, separator, fideid, name] = match
		name = name.trim()
		if separator == ',' and /^"(?:[^\"]|"")*"$/.test name
			name = name.slice(1, -1).replace /""/g, '"'
		else if name.includes separator
			name = ''
		unless name.trim()
			return {rows, error: "Line #{index + 1}: enter a player name. Put CSV names containing commas in double quotes."}
		rows.push {elo: elo or '0', fideid, name}
	{rows}

updateCount = ->
	{rows, error} = readPlayers()
	playerCount.textContent = error ? "#{rows.length} players"

export clear = ->
	players.value = ""
	updateCount()

export initialize = ->

	printStyle = document.createElement 'style'
	printStyle.textContent = '''
		@media print {
			.no-print {
				display: none !important;
			}
			table {
				-webkit-print-color-adjust: exact;
				print-color-adjust: exact;
			}
			th {
				color: #fff !important;
				background-color: #2f4f6f !important;
			}
			#tables tbody td:nth-child(4) {
				background-color: #fff !important;
			}
		}
	'''
	document.head.appendChild printStyle

	unless document.querySelector 'link[rel="icon"]'
		icon = document.createElement 'link'
		icon.rel = 'icon'
		icon.href = 'data:image/svg+xml,' + encodeURIComponent '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="5" fill="#2f4f6f"/><path fill="#fff" d="M8 7h4v5h2V7h4v5h2V7h4v8l-3 3v6h3v3H8v-3h3v-6l-3-3z"/></svg>'
		document.head.appendChild icon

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
			label 'for':'player-list', 'Elo and FIDE id (both optional), then name. Separate fields with commas, semicolons or tabs.'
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

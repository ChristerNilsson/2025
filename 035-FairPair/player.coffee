import {global} from './global.js'
import {elo_formula,performance} from './rating.js'

export class Player

	constructor : (@id, @name, @elo, @fideid) ->

#		[@elo, @name, @fideid] = @eloNameFide.split '|'
#		echo @elo, @name, @fideid

		@born = "0000"
		@federation = "   "
		@sex = " "
		@title = "   "
		@opp = [] # används endast av Floating
		@col = "" # används endast av Floating
		@summa = 0
		@PR = 0

	balance : ->
		b = 0
		for c in @col
			if c == 'w' then b++
			if c == 'b' then b--
		b

	toString : -> "#{String(@elo).padStart 4, '0'}|#{@name}|#{@fideid}"

	effectiveElo : -> Number(@elo) or 1400

	updatePerformance : (games) ->
		ratings = []
		points = 0
		ownElo = @effectiveElo()
		for [_, opponent, color, result] in games
			if opponent == global.frirond
				ratings.push ownElo
				points += 0.5
			else
				elo = global.players[opponent].effectiveElo()
				ratings.push elo
				played = '012'.indexOf result
				points += if played >= 0 then played / 2 else elo_formula(ownElo - elo)

		@PR = performance points, ratings, ownElo

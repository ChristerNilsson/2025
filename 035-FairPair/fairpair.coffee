import { Edmonds } from './blossom.js'  

range = _.range
echo = console.log
accum = 0

export class FairPair 
	constructor : (@players, @settings) ->
		@N = @players.length
		if @settings.sort==1 then @players.sort (a,b) -> a.elo - b.elo
		@matrix = (("•" for i in range @N) for j in range @N)
		@rounds = []

		for r in range @settings.ROUNDS
			echo 'lottning',r
			edges = @makeEdges()
			edmonds = new Edmonds edges
			magic = edmonds.maxWeightMatching edges
			if magic.length != @N or magic.some((opponent) -> opponent < 0)
				@useRoundRobin()
				break
			@rounds.unshift @updatePlayers magic,r

		for p in @players
			delete p.opp
			delete p.col

	useRoundRobin : ->
		@rounds = []
		@matrix = ((if i == j then ' ' else '•' for j in range @N) for i in range @N)
		for player in @players
			player.opp = []
			player.col = ''

		order = range @N
		for r in range @settings.ROUNDS
			matching = Array @N
			for board in range @N / 2
				a = order[board]
				b = order[@N - 1 - board]
				matching[a] = b
				matching[b] = a
			@rounds.unshift @updatePlayers matching, r
			order.splice 1, 0, order.pop()

	makeEdges : ->
		edges = [] 
		for i in range @N
			a = @players[i]
			for j in range @N
				if i==j then @matrix[i][j] = ' '
				b = @players[j]
				diff = Math.abs a.elo - b.elo
				if @ok a,b then edges.push [i, j, 10000 - diff ** 1.01]
		edges

	ok : (a,b) -> 
		if a.id == b.id then return false
		if a.id in b.opp then return false
		if @settings.GAMES == 2 then return true
		Math.abs(a.balance() + b.balance()) < 1 #@settings.BALANCE

	save : (a, b, ca, cb, ia, ib) ->
		a.col += ca
		b.col += cb
		@tables.push [ia, ib]

	updatePlayers : (magic,r) -> 
		@tables = []
		flip = false # om två spelare har diff==0, ska varannan bli vit, varannan svart
		for id in magic
			i = id
			j = magic[id]
			if i == @matrix.length or j == @matrix[0].length then continue
			@matrix[i][j] = "#{'123456789abcdefghijklmnopqrstuvwxyzåäö'[r]}"
			if i > j then continue
			diff = Math.abs @players[i].elo - @players[j].elo
			accum += diff
			a = @players[i]
			b = @players[j]
			a.opp.push j
			b.opp.push i
			diff = a.balance() - b.balance()
			if diff > 0
				@save a,b,'b','w',j,i
			else if diff < 0
				@save a,b,'w','b',i,j
			else 
				if flip
					@save a,b,'b','w',j,i 
				else 
					@save a,b,'w','b',i,j
				flip = not flip
		echo 'accum',accum
		@tables 

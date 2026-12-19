local M = {}

local get_text = function(node, ctx)
  return ctx.text(node)
end

local function extract_string(nodes)
	for _, n in ipairs(nodes) do
		if n.kind == "symexp" then
			return n.sym
		end
	end
	return nil
end

local symbol_map = {
	["->"] = "rightarrow",
	["<-"] = "leftarrow",
	["<->"] = "leftrightarrow",
	["=>"] = "Rightarrow",
	["<="] = "leq",
	[">="] = "geq",
	["!="] = "neq",
	[":="] = "coloneq",
	["<=>"] = "Leftrightarrow",
	["|->"] = "mapsto",
	["==>"] = "Longrightarrow",
	["||"] = "‖",
	["|"] = "|",
	["+"] = "+",
	["-"] = "-",
	["*"] = "·",
	["="] = "=",
	["<"] = "<",
	[">"] = ">",
}

local ident_map = {
	inter = "inter",
	without = "setminus",
	perp = "perp",
	union = "union",
	alpha = "alpha",
	beta = "beta",
	gamma = "gamma",
	delta = "delta",
	epsilon = "epsilon",
	zeta = "zeta",
	eta = "eta",
	theta = "theta",
	iota = "iota",
	kappa = "kappa",
	lambda = "lambda",
	mu = "mu",
	nu = "nu",
	xi = "xi",
	pi = "pi",
	rho = "rho",
	sigma = "sigma",
	tau = "tau",
	upsilon = "upsilon",
	phi = "phi",
	chi = "chi",
	psi = "psi",
	omega = "omega",
	oo = "infty",
	Gamma = "Gamma",
	Delta = "Delta",
	Theta = "Theta",
	Lambda = "Lambda",
	Xi = "Xi",
	Pi = "Pi",
	Sigma = "Sigma",
	Upsilon = "Upsilon",
	Phi = "Phi",
	Psi = "Psi",
	Omega = "Omega",
	forall = "forall",
	exists = "exists",
	["in"] = "in",
	subset = "subset",
	supset = "supset",
	subseteq = "subseteq",
	supseteq = "supseteq",
	infinity = "infty",
	nothing = "emptyset",
	diff = "partial",
	partial = "partial",
	nabla = "nabla",
	gradient = "nabla",
	compose = "circ",
	div = "div",
	times = "times",
	approx = "approx",
	equiv = "equiv",
	prec = "prec",
	succ = "succ",
	sim = "sim",
	simeq = "simeq",
	doteq = "doteq",
	cdot = "cdot",
	dots = "cdots",
	cdots = "cdots",
	vdots = "vdots",
	ddots = "ddots",
	ldots = "ldots",
	frac = "frac",
	sqrt = "sqrt",
	root = "root",
	hat = "hat",
	tilde = "sim",
	dot = "cdot",
	ddot = "ddot",
	dddot = "dddot",
	arrow = "vec",
	macron = "overline",
	overline = "overline",
	dash = "dash",
	grave = "grave",
	acute = "acute",
	breve = "breve",
	circle = "circle",
	caron = "caron",
	bold = "boldsymbol",
	bb = "mathbb",
	cal = "mathcal",
	frak = "mathfrak",
	italic = "mathit",
	mono = "mathtt",
	upright = "upright",
	sans = "sans",
	scr = "scr",
	sum = "sum",
	product = "prod",
	integral = "int",
	abs = "bar",
	norm = "Vert",
	floor = "floor",
	ceil = "ceil",
	round = "round",
	cancel = "cancel",
	underline = "underline",
	strike = "strike",
	overbrace = "overbrace",
	underbrace = "underbrace",
	overbracket = "overbracket",
	underbracket = "underbracket",
	overparen = "overparen",
	underparen = "underparen",
	overshell = "overshell",
	undershell = "undershell",
	mid = "mid",
	sin = "sin",
	cos = "cos",
	tan = "tan",
	sec = "sec",
	csc = "csc",
	cot = "cot",
	sinh = "sinh",
	cosh = "cosh",
	tanh = "tanh",
	arccos = "arccos",
	arcsin = "arcsin",
	arctan = "arctan",
	log = "log",
	ln = "ln",
	exp = "exp",
	det = "det",
	gcd = "gcd",
	mod = "bmod",
	max = "max",
	min = "min",
	lim = "lim",
	sup = "sup",
	inf = "inf",
	arg = "arg",
	dim = "dim",
	ker = "ker",
	hom = "hom",
	deg = "deg",
	dif = "dif",
	text = "text",
	op = "op",
	lr = "lr",
	["and"] = "wedge",
	["or"] = "vee",
	["not"] = "neg",
	arrows = "rightrightarrows",
	tack = "vdash",
	Alpha = "Alpha",
	Beta = "Beta",
	Chi = "Chi",
	Digamma = "Digamma",
	Epsilon = "Epsilon",
	Eta = "Eta",
	Im = "Im",
	Iota = "Iota",
	Kappa = "Kappa",
	Mu = "Mu",
	Nu = "Nu",
	Omicron = "Omicron",
	Re = "Re",
	Rho = "Rho",
	Tau = "Tau",
	Zeta = "Zeta",
	amp = "mathampersand",
	angle = "angle",
	angzarr = "rangledownzigzagarrow",
	ast = "ast",
	asymp = "asymp",
	at = "mathatsign",
	backslash = "backslash",
	bar = "vert",
	bracket = { "[" },
	excl = "mathexclam",
	fence = { "⧘" },
	because = "because",
	bot = "bot",
	bowtie = "bowtie",
	brace = "lbrace",
	bullet = "textbullet",
	caret = "caretinsert",
	checkmark = "checkmark",
	chevron = "langle",
	colon = "mathcolon",
	comma = "mathcomma",
	complement = "complement",
	convolve = "ast",
	corner = "ulcorner",
	dagger = "dagger",
	diameter = "diameter",
	bag = { "⟅" },
	note = "quarternote",
	paren = { "(" },
	shell = { "❲" },
	die = "dicevi",
	digamma = "digamma",
	divides = "mid",
	dollar = "textdollar",
	ell = "ell",
	ellipse = "whthorzoval",
	emptyset = "emptyset",
	eq = "equal",
	errorbar = "errbarsquare",
	euro = "euro",
	flat = "flat",
	forces = "Vdash",
	frown = "frown",
	gt = "greater",
	harpoon = "rightharpoonup",
	harpoons = "rightharpoonsupdown",
	hash = "mathoctothorpe",
	hexa = "varhexagon",
	hourglass = "hourglass",
	hyph = "mathhyphen",
	image = "image",
	interleave = "interleave",
	join = "Join",
	laplace = "increment",
	lat = "lat",
	lozenge = "lozenge",
	lt = "less",
	maltese = "maltese",
	mapsfrom = "mapsfrom",
	mapsto = "mapsto",
	mars = "male",
	minus = "minus",
	miny = "tminus",
	models = "models",
	multimap = "multimap",
	mustache = "lmoustache",
	natural = "natural",
	omicron = "omicron",
	original = "original",
	parallel = "parallel",
	parallelogram = "parallelogram",
	pataca = "textdollar",
	pee = "wp",
	penta = "pentagon",
	percent = "mathpercent",
	peso = "textdollar",
	pilcrow = "textparagraph",
	plus = "mathplus",
	pound = "textsterling",
	prime = "prime",
	prop = "propto",
	qed = "qed",
	quest = "mathquestion",
	ratio = "mathratio",
	rect = "hrectangle",
	section = "textsection",
	semi = "mathsemicolon",
	sharp = "sharp",
	slash = "mathslash",
	smash = "smashtimes",
	smile = "smile",
	smt = "smt",
	spacebar = "textvisiblespace",
	square = "square",
	star = "star",
	suit = "clubsuit",
	sun = "astrosun",
	therefore = "therefore",
	tiny = "tplus",
	top = "top",
	triangle = "triangle",
	venus = "venus",
	wreath = "wr",
	xor = "oplus",
	yen = "textyen",
	yuan = "textyen",
}

local consumes_args = {
	sqrt = 1,
	hat = 1,
	tilde = 1,
	dot = 1,
	ddot = 1,
	dddot = 1,
	circle = 1,
	caron = 1,
	vec = 1,
	overline = 1,
	dash = 1,
	grave = 1,
	acute = 1,
	breve = 1,
	boldsymbol = 1,
	mathbb = 1,
	mathcal = 1,
	mathfrak = 1,
	mathit = 1,
	mathtt = 1,
	cancel = 1,
	underline = 1,
	strike = 1,
	overbrace = 1,
	underbrace = 1,
	overbracket = 1,
	underbracket = 1,
	overparen = 1,
	underparen = 1,
	overshell = 1,
	undershell = 1,
	bar = 1,
	Vert = 1,
	floor = 1,
	ceil = 1,
	round = 1,
	upright = 1,
	sans = 1,
	scr = 1,
}

local block_fns = {
	mat = "pmatrix",
	cases = "cases",
	binom = "binom",
	vec = "vec",
}

local field_map = {
	["integral.double"] = "iint",
	["integral.triple"] = "iiint",
	["integral.cont"] = "oint",
	["integral.cw"] = "clwintegral",
	["integral.ccw"] = "awint",
	["integral.surf"] = "oiint",
	["integral.vol"] = "oiiint",
	["dot.double"] = "ddot",
	["dot.triple"] = "dddot",
	["dot.quad"] = "ddddot",
	["in.not"] = "notin",
	["plus.minus"] = "pm",
	["minus.plus"] = "mp",
	["lt.tri"] = "lhd",
	["gt.tri"] = "rhd",
	["lt.eq"] = "leq",
	["gt.eq"] = "geq",
	["prec.eq"] = "preceq",
	["succ.eq"] = "succeq",
	["prec.eq.not"] = "precneqq",
	["succ.eq.not"] = "succneqq",
	["prec.eq.tilde"] = "precapprox",
	["succ.eq.tilde"] = "succapprox",
	["prec.tilde"] = "precsim",
	["succ.tilde"] = "succsim",
	["arrow.l"] = "leftarrow",
	["arrow.r"] = "rightarrow",
	["arrow.l.r"] = "leftrightarrow",
	["arrow.t"] = "uparrow",
	["arrow.b"] = "downarrow",
	["tilde.eq"] = "simeq",
	["tilde.eq.not"] = "nsimeq",
	["tilde.eq.rev"] = "backsimeq",
	["tilde.not"] = "nsim",
	["star.op"] = "star",
	["slash.op"] = "slash",
	["angle.l"] = "langle",
	["angle.r"] = "rangle",
	["chevron.l"] = { "⟨" },
	["chevron.r"] = { "⟩" },
	["chevron.l.curly"] = { "⧼" },
	["chevron.r.curly"] = { "⧽" },
	["chevron.l.dot"] = { "⦑" },
	["chevron.r.dot"] = { "⦒" },
	["chevron.l.closed"] = { "⦉" },
	["chevron.r.closed"] = { "⦊" },
	["chevron.l.double"] = { "⟪" },
	["chevron.r.double"] = { "⟫" },
	["union.big"] = "bigcup",
	["union.small"] = "union",
	["union.sq"] = "sqcup",
	["union.dot"] = "cupdot",
	["union.plus"] = "uplus",
	["inter.big"] = "bigcap",
	["inter.small"] = "inter",
	["inter.sq"] = "sqcap",
	["subset.eq"] = "subseteq",
	["subset.eq.not"] = "nsubseteq",
	["subset.eq.sq"] = "sqsubseteq",
	["subset.dot"] = "subsetdot",
	["subset.eq.rev"] = "supseteq",
	["supset.eq"] = "supseteq",
	["supset.eq.not"] = "nsupseteq",
	["supset.eq.sq"] = "sqsupseteq",
	["supset.dot"] = "supsetdot",
	["supset.eq.rev"] = "subseteq",
	equiv = "equiv",
	["equiv.not"] = "nequiv",
	["eq.triple"] = "equiv",
	["eq.not"] = "neq",
	["tack.r"] = "vdash",
	["tack.r.not"] = "nvdash",
	["tack.r.double"] = "vDash",
	["tack.r.double.not"] = "nvDash",
	["tack.r.long"] = "vlongdash",
	["tack.l"] = "dashv",
	["tack.t"] = "bot",
	["tack.b"] = "top",
	models = "models",
	["lt.tri.eq"] = "unlhd",
	["gt.tri.eq"] = "unrhd",
	["lt.tri.eq.not"] = "ntrianglelefteq",
	["gt.tri.eq.not"] = "ntrianglerighteq",
	["lt.tri.slanted"] = "vartriangleleft",
	["gt.tri.slanted"] = "vartriangleright",
	arrow = "rightarrow",
	brace = "lbrace",
	bar = "vert",
	dot = "cdot",
	tilde = "sim",
	["Omega.inv"] = "mho",
	["Theta.alt"] = "mupvarTheta",
	["amp.inv"] = "upand",
	["and.big"] = "bigwedge",
	["and.curly"] = "curlywedge",
	["and.dot"] = "wedgedot",
	["and.double"] = "ElzAnd",
	["angle.acute"] = "angdnr",
	["angle.arc"] = "measuredangle",
	["angle.arc.rev"] = "measuredangleleft",
	["angle.azimuth"] = "rangledownzigzagarrow",
	["angle.obtuse"] = "wideangledown",
	["angle.rev"] = "revangle",
	["angle.right"] = "rightangle",
	["angle.right.arc"] = "rightanglearc",
	["angle.right.dot"] = "rightanglemdot",
	["angle.right.square"] = "Angle",
	["angle.s"] = "angles",
	["angle.spatial"] = "threedangle",
	["angle.spheric"] = "sphericalangle",
	["angle.spheric.rev"] = "Elzlpargt",
	["angle.spheric.t"] = "sphericalangleup",
	["approx.eq"] = "approxeq",
	["approx.not"] = "napprox",
	["approx.hat"] = "hatapprox",
	["arrow.r.long.bar"] = "longmapsto",
	["arrow.r.bar"] = "mapsto",
	["arrow.r.curve"] = "rightdowncurvedarrow",
	["arrow.r.dashed"] = "rightdasharrow",
	["arrow.r.dotted"] = "rightdotarrow",
	["arrow.r.double"] = "Rightarrow",
	["arrow.r.double.bar"] = "Mapsto",
	["arrow.r.double.long"] = "Longrightarrow",
	["arrow.r.double.long.bar"] = "Longmapsto",
	["arrow.r.double.not"] = "nRightarrow",
	["arrow.r.double.struck"] = "nvRightarrow",
	["arrow.r.hook"] = "hookrightarrow",
	["arrow.r.long"] = "longrightarrow",
	["arrow.r.long.squiggly"] = "longrightsquigarrow",
	["arrow.r.loop"] = "looparrowright",
	["arrow.r.not"] = "nrightarrow",
	["arrow.r.quad"] = "RRightarrow",
	["arrow.r.squiggly"] = "rightsquigarrow",
	["arrow.r.stop"] = "rightarrowbar",
	["arrow.r.stroked"] = "rightwhitearrow",
	["arrow.r.struck"] = "nvrightarrow",
	["arrow.r.dstruck"] = "nVrightarrow",
	["arrow.r.tail"] = "rightarrowtail",
	["arrow.r.tail.struck"] = "nvrightarrowtail",
	["arrow.r.tail.dstruck"] = "nVrightarrowtail",
	["arrow.r.tilde"] = "similarrightarrow",
	["arrow.r.triple"] = "Rrightarrow",
	["arrow.r.twohead"] = "twoheadrightarrow",
	["arrow.r.twohead.bar"] = "twoheadmapsto",
	["arrow.r.twohead.struck"] = "nvtwoheadrightarrow",
	["arrow.r.twohead.dstruck"] = "nVtwoheadrightarrow",
	["arrow.r.twohead.tail"] = "twoheadrightarrowtail",
	["arrow.r.twohead.tail.struck"] = "nvtwoheadrightarrowtail",
	["arrow.r.twohead.tail.dstruck"] = "nVtwoheadrightarrowtail",
	["arrow.r.open"] = "rightarrowtriangle",
	["arrow.r.wave"] = "leadsto",
	["arrow.l.bar"] = "mapsfrom",
	["arrow.l.curve"] = "leftdowncurvedarrow",
	["arrow.l.dashed"] = "leftdasharrow",
	["arrow.l.dotted"] = "leftdotarrow",
	["arrow.l.double"] = "Leftarrow",
	["arrow.l.double.bar"] = "Mapsfrom",
	["arrow.l.double.long"] = "Longleftarrow",
	["arrow.l.double.long.bar"] = "Longmapsfrom",
	["arrow.l.double.not"] = "nLeftarrow",
	["arrow.l.double.struck"] = "nvLeftarrow",
	["arrow.l.hook"] = "hookleftarrow",
	["arrow.l.long"] = "gets",
	["arrow.l.long.bar"] = "longmapsfrom",
	["arrow.l.long.squiggly"] = "longleftsquigarrow",
	["arrow.l.loop"] = "looparrowleft",
	["arrow.l.not"] = "nleftarrow",
	["arrow.l.quad"] = "LLeftarrow",
	["arrow.l.squiggly"] = "leftsquigarrow",
	["arrow.l.stop"] = "barleftarrow",
	["arrow.l.stroked"] = "leftwhitearrow",
	["arrow.l.struck"] = "nvleftarrow",
	["arrow.l.dstruck"] = "nVleftarrow",
	["arrow.l.tail"] = "leftarrowtail",
	["arrow.l.tail.struck"] = "nvleftarrowtail",
	["arrow.l.tail.dstruck"] = "nVleftarrowtail",
	["arrow.l.tilde"] = "similarleftarrow",
	["arrow.l.triple"] = "Lleftarrow",
	["arrow.l.twohead"] = "twoheadleftarrow",
	["arrow.l.twohead.bar"] = "twoheadmapsfrom",
	["arrow.l.twohead.struck"] = "nvtwoheadleftarrow",
	["arrow.l.twohead.dstruck"] = "nVtwoheadleftarrow",
	["arrow.l.twohead.tail"] = "twoheadleftarrowtail",
	["arrow.l.twohead.tail.struck"] = "nvtwoheadleftarrowtail",
	["arrow.l.twohead.tail.dstruck"] = "nVtwoheadleftarrowtail",
	["arrow.l.open"] = "leftarrowtriangle",
	["arrow.l.wave"] = "arrowwaveright",
	["arrow.t.bar"] = "mapsup",
	["arrow.t.curve"] = "uprightcurvearrow",
	["arrow.t.dashed"] = "updasharrow",
	["arrow.t.double"] = "Uparrow",
	["arrow.t.quad"] = "UUparrow",
	["arrow.t.stop"] = "UpArrowBar",
	["arrow.t.stroked"] = "upwhitearrow",
	["arrow.t.struck"] = "uparrowbarred",
	["arrow.t.dstruck"] = "nHuparrow",
	["arrow.t.triple"] = "Uuparrow",
	["arrow.t.twohead"] = "twoheaduparrow",
	["arrow.b.bar"] = "mapsdown",
	["arrow.b.curve"] = "downrightcurvedarrow",
	["arrow.b.dashed"] = "downdasharrow",
	["arrow.b.double"] = "Downarrow",
	["arrow.b.quad"] = "DDownarrow",
	["arrow.b.stop"] = "DownArrowBar",
	["arrow.b.stroked"] = "downwhitearrow",
	["arrow.b.struck"] = "downarrowbarred",
	["arrow.b.dstruck"] = "nHdownarrow",
	["arrow.b.triple"] = "Ddownarrow",
	["arrow.b.twohead"] = "twoheaddownarrow",
	["arrow.l.r.double"] = "Leftrightarrow",
	["arrow.l.r.double.long"] = "Longleftrightarrow",
	["arrow.l.r.double.not"] = "nLeftrightarrow",
	["arrow.l.r.double.struck"] = "nvLeftrightarrow",
	["arrow.l.r.long"] = "longleftrightarrow",
	["arrow.l.r.not"] = "nleftrightarrow",
	["arrow.l.r.struck"] = "nvleftrightarrow",
	["arrow.l.r.dstruck"] = "nVleftrightarrow",
	["arrow.l.r.open"] = "leftrightarrowtriangle",
	["arrow.l.r.wave"] = "leftrightsquigarrow",
	["arrow.t.b"] = "updownarrow",
	["arrow.t.b.double"] = "Updownarrow",
	["arrow.tr"] = "nearrow",
	["arrow.tr.double"] = "Nearrow",
	["arrow.tr.hook"] = "hknearrow",
	["arrow.br"] = "searrow",
	["arrow.br.double"] = "Searrow",
	["arrow.br.hook"] = "hksearrow",
	["arrow.tl"] = "nwarrow",
	["arrow.tl.double"] = "Nwarrow",
	["arrow.tl.hook"] = "hknwarrow",
	["arrow.bl"] = "swarrow",
	["arrow.bl.double"] = "Swarrow",
	["arrow.bl.hook"] = "hkswarrow",
	["arrow.tl.br"] = "nwsearrow",
	["arrow.tr.bl"] = "neswarrow",
	["arrow.ccw"] = "circlearrowleft",
	["arrow.ccw.half"] = "curvearrowleft",
	["arrow.cw"] = "circlearrowright",
	["arrow.cw.half"] = "curvearrowright",
	["arrow.zigzag"] = "downzigzagarrow",
	["arrows.rr"] = "rightrightarrows",
	["arrows.ll"] = "leftleftarrows",
	["arrows.tt"] = "upuparrows",
	["arrows.bb"] = "downdownarrows",
	["arrows.lr"] = "leftrightarrows",
	["arrows.lr.stop"] = "barleftarrowrightarrowbar",
	["arrows.rl"] = "rightleftarrows",
	["arrows.tb"] = "dblarrowupdown",
	["arrows.bt"] = "DownArrowUpArrow",
	["arrows.rrr"] = "rightthreearrows",
	["arrows.lll"] = "leftthreearrows",
	["ast.op"] = "ast",
	["ast.op.o"] = "circledast",
	["ast.square"] = "boxast",
	["asymp.not"] = "nasymp",
	["backslash.o"] = "obslash",
	["backslash.not"] = "rsolbar",
	["bar.v"] = "vert",
	["bar.v.double"] = "Vert",
	["bar.v.triple"] = "Elztfnc",
	["bar.v.o"] = "circledvert",
	["bar.h"] = "horizbar",
	["bowtie.stroked"] = "bowtie",
	["bowtie.stroked.big"] = "Join",
	["bowtie.stroked.big.l"] = "leftouterjoin",
	["bowtie.stroked.big.r"] = "rightouterjoin",
	["bowtie.stroked.big.l.r"] = "fullouterjoin",
	["bowtie.filled"] = "fbowtie",
	["bowtie.filled.l"] = "lfbowtie",
	["bowtie.filled.r"] = "rfbowtie",
	["brace.l"] = { "{" },
	["brace.r"] = { "}" },
	["brace.l.stroked"] = { "⦃" },
	["brace.r.stroked"] = { "⦄" },
	["brace.t"] = { "⏞" },
	["brace.b"] = { "⏟" },
	["bullet.op"] = "bullet",
	["bullet.o"] = "circledbullet",
	["bullet.stroked"] = "smwhtcircle",
	["bullet.stroked.o"] = "circledwhitebullet",
	["bullet.hole"] = "Elzrvbull",
	["bullet.hyph"] = "hyphenbullet",
	["cc.nd"] = "circledequal",
	["ceil.r"] = "rceil",
	["circle.stroked"] = "bigcirc",
	["circle.stroked.tiny"] = "circ",
	["circle.stroked.small"] = "mdsmwhtcircle",
	["circle.stroked.big"] = "lgwhtcircle",
	["circle.filled"] = "mdlgblkcircle",
	["circle.filled.tiny"] = "mdsmblkcircle",
	["circle.filled.small"] = "bullet",
	["circle.filled.big"] = "lgblkcircle",
	["circle.dotted"] = "dottedcircle",
	["colon.double"] = "Colon",
	["colon.tri.op"] = "Elztdcol",
	["colon.eq"] = "coloneq",
	["colon.double.eq"] = "Coloneq",
	["compose.o"] = "circledcirc",
	["convolve.o"] = "circledast",
	["corner.l.t"] = "ulcorner",
	["corner.l.b"] = "llcorner",
	["corner.r.t"] = "urcorner",
	["corner.r.b"] = "lrcorner",
	["dagger.double"] = "textdaggerdbl",
	["dash.colon"] = "dashcolon",
	["dash.o"] = "circleddash",
	["dash.wave.double"] = "hzigzag",
	["diamond.stroked"] = "Diamond",
	["diamond.stroked.small"] = "diamond",
	["diamond.stroked.medium"] = "mdwhtdiamond",
	["diamond.stroked.dot"] = "diamondcdot",
	["diamond.filled"] = "mdlgblkdiamond",
	["diamond.filled.medium"] = "mdblkdiamond",
	["diamond.filled.small"] = "smblkdiamond",
	["die.six"] = "dicevi",
	["die.five"] = "dicev",
	["die.four"] = "diceiv",
	["die.three"] = "diceiii",
	["die.two"] = "diceii",
	["die.one"] = "dicei",
	["div.o"] = "odiv",
	["div.slanted.o"] = "odotslashdot",
	["divides.not"] = "nmid",
	["divides.not.rev"] = "revnmid",
	["dot.op"] = "cdot",
	["dot.basic"] = "mathperiod",
	["dot.c"] = "cdotp",
	["dot.o"] = "odot",
	["dot.o.big"] = "bigodot",
	["dot.square"] = "boxdot",
	["dots.h.c"] = "cdots",
	["dots.h"] = "...",
	["dots.v"] = "vdots",
	["dots.down"] = "downslopeellipsis",
	["dots.up"] = "upslopeellipsis",
	["ellipse.stroked.h"] = "whthorzoval",
	["ellipse.stroked.v"] = "whtvertoval",
	["ellipse.filled.h"] = "blkhorzoval",
	["ellipse.filled.v"] = "blkvertoval",
	["emptyset.zero"] = "varnothing",
	["emptyset.arrow.r"] = "emptysetoarr",
	["emptyset.arrow.l"] = "emptysetoarrl",
	["emptyset.bar"] = "emptysetobar",
	["emptyset.circle"] = "emptysetocirc",
	["emptyset.rev"] = "revemptyset",
	["epsilon.alt"] = "mupepsilon",
	["epsilon.alt.rev"] = "backepsilon",
	["eq.ast"] = "asteq",
	["eq.star"] = "starequal",
	["eq.o"] = "circledequal",
	["eq.colon"] = "eqcolon",
	["eq.dot"] = "doteq",
	["eq.dots"] = "doteqdot",
	["eq.dots.down"] = "fallingdotseq",
	["eq.dots.up"] = "risingdotseq",
	["eq.def"] = "eqdef",
	["eq.delta"] = "triangleq",
	["eq.equi"] = "veeeq",
	["eq.est"] = "estimates",
	["eq.gt"] = "eqgtr",
	["eq.lt"] = "eqless",
	["eq.m"] = "measeq",
	["eq.prec"] = "curlyeqprec",
	["eq.quest"] = "questeq",
	["eq.succ"] = "curlyeqsucc",
	["eq.triple.not"] = "nequiv",
	["eq.quad"] = "Equiv",
	["errorbar.square.stroked"] = "errbarsquare",
	["errorbar.square.filled"] = "errbarblacksquare",
	["errorbar.diamond.stroked"] = "errbardiamond",
	["errorbar.diamond.filled"] = "errbarblackdiamond",
	["errorbar.circle.stroked"] = "errbarcircle",
	["errorbar.circle.filled"] = "errbarblackcircle",
	["excl.double"] = "Exclam",
	["exists.not"] = "nexists",
	["fence.dotted"] = "Elzddfnc",
	["floor.r"] = "rfloor",
	["forces.not"] = "nVdash",
	["gt.o"] = "ogreaterthan",
	["gt.dot"] = "gtrdot",
	["gt.quest"] = "gtquest",
	["gt.approx"] = "gtrapprox",
	["gt.arc"] = "gtcc",
	["gt.arc.eq"] = "gescc",
	["gt.closed"] = "rhd",
	["gt.closed.eq"] = "trianglerighteq",
	["gt.closed.eq.not"] = "ntrianglerighteq",
	["gt.closed.not"] = "ntriangleright",
	["gt.double"] = "gg",
	["gt.double.nested"] = "NestedGreaterGreater",
	["gt.eq.slant"] = "geqslant",
	["gt.eq.lt"] = "gtreqless",
	["gt.eq.not"] = "ngeq",
	["gt.equiv"] = "geqq",
	["gt.lt"] = "gtrless",
	["gt.lt.not"] = "notgreaterless",
	["gt.neq"] = "gneq",
	["gt.napprox"] = "gnapprox",
	["gt.nequiv"] = "gneqq",
	["gt.not"] = "ngtr",
	["gt.ntilde"] = "gnsim",
	["gt.tilde"] = "gtrsim",
	["gt.tilde.not"] = "ngtrsim",
	["gt.tri.not"] = "ntriangleright",
	["gt.triple"] = "verymuchgreater",
	["gt.triple.nested"] = "gggnest",
	["harpoon.rt"] = "rightharpoonup",
	["harpoon.rt.bar"] = "RightTeeVector",
	["harpoon.rt.stop"] = "RightVectorBar",
	["harpoon.rb"] = "rightharpoondown",
	["harpoon.rb.bar"] = "DownRightTeeVector",
	["harpoon.rb.stop"] = "DownRightVectorBar",
	["harpoon.lt"] = "leftharpoonup",
	["harpoon.lt.bar"] = "LeftTeeVector",
	["harpoon.lt.stop"] = "LeftVectorBar",
	["harpoon.lb"] = "leftharpoondown",
	["harpoon.lb.bar"] = "DownLeftTeeVector",
	["harpoon.lb.stop"] = "DownLeftVectorBar",
	["harpoon.tl"] = "upharpoonleft",
	["harpoon.tl.bar"] = "LeftUpTeeVector",
	["harpoon.tl.stop"] = "LeftUpVectorBar",
	["harpoon.tr"] = "upharpoonright",
	["harpoon.tr.bar"] = "RightUpTeeVector",
	["harpoon.tr.stop"] = "RightUpVectorBar",
	["harpoon.bl"] = "downharpoonleft",
	["harpoon.bl.bar"] = "LeftDownTeeVector",
	["harpoon.bl.stop"] = "LeftDownVectorBar",
	["harpoon.br"] = "downharpoonright",
	["harpoon.br.bar"] = "RightDownTeeVector",
	["harpoon.br.stop"] = "RightDownVectorBar",
	["harpoon.lt.rt"] = "LeftRightVector",
	["harpoon.lb.rb"] = "DownLeftRightVector",
	["harpoon.lb.rt"] = "leftrightharpoondownup",
	["harpoon.lt.rb"] = "leftrightharpoonupdown",
	["harpoon.tl.bl"] = "LeftUpDownVector",
	["harpoon.tr.br"] = "RightUpDownVector",
	["harpoon.tl.br"] = "updownharpoonleftright",
	["harpoon.tr.bl"] = "updownharpoonrightleft",
	["harpoons.rtrb"] = "rightharpoonsupdown",
	["harpoons.blbr"] = "downharpoonsleftright",
	["harpoons.bltr"] = "ReverseUpEquilibrium",
	["harpoons.lbrb"] = "leftrightharpoonsdown",
	["harpoons.ltlb"] = "leftharpoonsupdown",
	["harpoons.ltrb"] = "leftrightharpoons",
	["harpoons.ltrt"] = "leftrightharpoonsup",
	["harpoons.rblb"] = "rightleftharpoonsdown",
	["harpoons.rtlb"] = "rightleftharpoons",
	["harpoons.rtlt"] = "rightleftharpoonsup",
	["harpoons.tlbr"] = "UpEquilibrium",
	["harpoons.tltr"] = "upharpoonsleftright",
	["hexa.stroked"] = "varhexagon",
	["hexa.filled"] = "varhexagonblack",
	["hourglass.stroked"] = "hourglass",
	["hourglass.filled"] = "blackhourglass",
	["in.rev"] = "ni",
	["in.rev.not"] = "nni",
	["in.rev.small"] = "smallni",
	["in.small"] = "smallin",
	["infinity.bar"] = "nvinfty",
	["infinity.incomplete"] = "iinfin",
	["infinity.tie"] = "tieinfty",
	["integral.arrow.hook"] = "intlarhk",
	["integral.cont.ccw"] = "ointctrclockwise",
	["integral.cont.cw"] = "varointclockwise",
	["integral.dash"] = "ElzCint",
	["integral.dash.double"] = "intBar",
	["integral.quad"] = "iiiint",
	["integral.inter"] = "intcap",
	["integral.slash"] = "clockoint",
	["integral.square"] = "sqrint",
	["integral.times"] = "intx",
	["integral.union"] = "intcup",
	["inter.and"] = "capwedge",
	["inter.dot"] = "capdot",
	["inter.double"] = "Cap",
	["inter.sq.serif"] = "sqcap",
	["inter.sq.big"] = "ElzThr",
	["inter.sq.double"] = "Sqcap",
	["interleave.big"] = "biginterleave",
	["interleave.struck"] = "nhVvert",
	["iota.inv"] = "turnediota",
	["join.r"] = "rightouterjoin",
	["join.l"] = "leftouterjoin",
	["join.l.r"] = "fullouterjoin",
	["kappa.alt"] = "varkappa",
	["lat.eq"] = "late",
	["lozenge.stroked"] = "lozenge",
	["lozenge.stroked.small"] = "smwhtlozenge",
	["lozenge.stroked.medium"] = "mdwhtlozenge",
	["lozenge.filled"] = "blacklozenge",
	["lozenge.filled.small"] = "smblklozenge",
	["lozenge.filled.medium"] = "mdblklozenge",
	["lt.o"] = "olessthan",
	["lt.dot"] = "lessdot",
	["lt.quest"] = "ltquest",
	["lt.approx"] = "lessapprox",
	["lt.arc"] = "ltcc",
	["lt.arc.eq"] = "lescc",
	["lt.closed"] = "lhd",
	["lt.closed.eq"] = "trianglelefteq",
	["lt.closed.eq.not"] = "ntrianglelefteq",
	["lt.closed.not"] = "ntriangleleft",
	["lt.double"] = "ll",
	["lt.double.nested"] = "NestedLessLess",
	["lt.eq.slant"] = "leqslant",
	["lt.eq.gt"] = "lesseqgtr",
	["lt.eq.not"] = "nleq",
	["lt.equiv"] = "leqq",
	["lt.gt"] = "lessgtr",
	["lt.gt.not"] = "notlessgreater",
	["lt.neq"] = "lneq",
	["lt.napprox"] = "lnapprox",
	["lt.nequiv"] = "lneqq",
	["lt.not"] = "nless",
	["lt.ntilde"] = "lnsim",
	["lt.tilde"] = "lesssim",
	["lt.tilde.not"] = "nlesssim",
	["lt.tri.not"] = "ntriangleleft",
	["lt.triple"] = "verymuchless",
	["lt.triple.nested"] = "lllnest",
	["mapsfrom.long"] = "longmapsfrom",
	["mapsto.long"] = "longmapsto",
	["minus.o"] = "ominus",
	["minus.dot"] = "dotminus",
	["minus.square"] = "boxminus",
	["minus.tilde"] = "eqsim",
	["minus.triangle"] = "triangleminus",
	["multimap.double"] = "dualmap",
	["mustache.l"] = "lmoustache",
	["mustache.r"] = "rmoustache",
	["note.quarter.alt"] = "quarternote",
	["note.eighth.alt"] = "eighthnote",
	["note.eighth.beamed"] = "twonotes",
	["nothing.zero"] = "varnothing",
	["nothing.arrow.r"] = "emptysetoarr",
	["nothing.arrow.l"] = "emptysetoarrl",
	["nothing.bar"] = "emptysetobar",
	["nothing.circle"] = "emptysetocirc",
	["nothing.rev"] = "revemptyset",
	["or.big"] = "bigvee",
	["or.curly"] = "curlyvee",
	["or.dot"] = "veedot",
	["or.double"] = "ElzOr",
	["parallel.struck"] = "nhpar",
	["parallel.o"] = "circledparallel",
	["parallel.eq"] = "equalparallel",
	["parallel.equiv"] = "equivVert",
	["parallel.not"] = "nparallel",
	["parallel.slanted.eq"] = "eparsl",
	["parallel.slanted.eq.tilde"] = "smeparsl",
	["parallel.slanted.equiv"] = "eqvparsl",
	["parallel.tilde"] = "parsim",
	["parallelogram.stroked"] = "parallelogram",
	["parallelogram.filled"] = "parallelogramblack",
	["paren.r.stroked"] = "Elroang",
	["penta.stroked"] = "pentagon",
	["penta.filled"] = "pentagonblack",
	["perp.o"] = "operp",
	["phi.alt"] = "mupphi",
	["pi.alt"] = "varpi",
	["plus.o"] = "oplus",
	["plus.o.l"] = "opluslhrim",
	["plus.o.r"] = "oplusrhrim",
	["plus.o.arrow"] = "rightarrowonoplus",
	["plus.o.big"] = "bigoplus",
	["plus.dot"] = "dotplus",
	["plus.double"] = "doubleplus",
	["plus.square"] = "boxplus",
	["plus.triangle"] = "triangleplus",
	["plus.triple"] = "tripleplus",
	["plus.hat"] = "plushat",
	["prec.approx"] = "precapprox",
	["prec.curly.eq"] = "preccurlyeq",
	["prec.curly.eq.not"] = "npreccurlyeq",
	["prec.double"] = "Prec",
	["prec.equiv"] = "preceqq",
	["prec.napprox"] = "precnapprox",
	["prec.neq"] = "precneq",
	["prec.nequiv"] = "precneqq",
	["prec.not"] = "nprec",
	["prec.ntilde"] = "precedesnotsimilar",
	["prime.rev"] = "backprime",
	["prime.double"] = "dprime",
	["prime.double.rev"] = "backdprime",
	["prime.triple"] = "trprime",
	["prime.triple.rev"] = "backtrprime",
	["prime.quad"] = "qprime",
	["product.co"] = "coprod",
	["quest.double"] = "Question",
	["rect.stroked.h"] = "hrectangle",
	["rect.stroked.v"] = "Elzvrecto",
	["rect.filled.h"] = "hrectangleblack",
	["rect.filled.v"] = "vrectangleblack",
	["rho.alt"] = "varrho",
	["shell.t"] = { "⏠" },
	["shell.b"] = { "⏡" },
	["sigma.alt"] = "final",
	["slash.o"] = "oslash",
	["slash.double"] = "sslash",
	["slash.triple"] = "trslash",
	["slash.big"] = "xsol",
	["smt.eq"] = "smte",
	["square.stroked"] = "square",
	["square.stroked.tiny"] = "smwhtsquare",
	["square.stroked.small"] = "mdsmwhtsquare",
	["square.stroked.medium"] = "mdwhtsquare",
	["square.stroked.big"] = "lgwhtsquare",
	["square.stroked.dotted"] = "dottedsquare",
	["square.stroked.rounded"] = "squoval",
	["square.filled"] = "blacksquare",
	["square.filled.tiny"] = "smblksquare",
	["square.filled.small"] = "mdsmblksquare",
	["square.filled.medium"] = "mdblksquare",
	["square.filled.big"] = "lgblksquare",
	["star.stroked"] = "bigwhitestar",
	["star.filled"] = "bigstar",
	["subset.approx"] = "subsetapprox",
	["subset.closed"] = "csub",
	["subset.closed.eq"] = "csube",
	["subset.double"] = "Subset",
	["subset.eq.dot"] = "subedot",
	["subset.eq.sq.not"] = "nsqsubseteq",
	["subset.equiv"] = "subseteqq",
	["subset.neq"] = "subsetneq",
	["subset.nequiv"] = "subsetneqq",
	["subset.not"] = "nsubset",
	["subset.plus"] = "subsetplus",
	["subset.sq"] = "sqsubset",
	["subset.sq.neq"] = "sqsubsetneq",
	["subset.tilde"] = "subsim",
	["subset.times"] = "submult",
	["succ.approx"] = "succapprox",
	["succ.curly.eq"] = "succcurlyeq",
	["succ.curly.eq.not"] = "nsucccurlyeq",
	["succ.double"] = "Succ",
	["succ.equiv"] = "succeqq",
	["succ.napprox"] = "succnapprox",
	["succ.neq"] = "succneq",
	["succ.nequiv"] = "succneqq",
	["succ.not"] = "nsucc",
	["succ.ntilde"] = "succnsim",
	["suit.club.filled"] = "clubsuit",
	["suit.club.stroked"] = "varclubsuit",
	["suit.diamond.filled"] = "vardiamondsuit",
	["suit.diamond.stroked"] = "diamondsuit",
	["suit.heart.filled"] = "varheartsuit",
	["suit.heart.stroked"] = "heartsuit",
	["suit.spade.filled"] = "spadesuit",
	["suit.spade.stroked"] = "varspadesuit",
	["sum.integral"] = "sumint",
	["supset.approx"] = "supsetapprox",
	["supset.closed"] = "csup",
	["supset.closed.eq"] = "csupe",
	["supset.double"] = "Supset",
	["supset.eq.dot"] = "supedot",
	["supset.eq.sq.not"] = "nsqsupseteq",
	["supset.equiv"] = "supseteqq",
	["supset.neq"] = "supsetneq",
	["supset.nequiv"] = "supsetneqq",
	["supset.not"] = "nsupset",
	["supset.plus"] = "supsetplus",
	["supset.sq"] = "sqsupset",
	["supset.sq.neq"] = "Elzsqspne",
	["supset.tilde"] = "supsim",
	["supset.times"] = "supmult",
	["tack.r.short"] = "assert",
	["tack.rr"] = "forcesextra",
	["tack.rr.not"] = "nvDash",
	["tack.rrr"] = "vDdash",
	["tack.l.long"] = "longdashv",
	["tack.l.short"] = "shortlefttack",
	["tack.l.double"] = "Dashv",
	["tack.ll"] = "Dashv",
	["tack.t.big"] = "bigbot",
	["tack.t.double"] = "Vbar",
	["tack.tt"] = "Vbar",
	["tack.t.short"] = "shortuptack",
	["tack.b.big"] = "bigtop",
	["tack.b.double"] = "barV",
	["tack.bb"] = "barV",
	["tack.b.short"] = "shortdowntack",
	["tack.l.r"] = "dashVdash",
	["theta.alt"] = "vartheta",
	["tilde.op"] = "sim",
	["tilde.dot"] = "dotsim",
	["tilde.equiv"] = "cong",
	["tilde.equiv.not"] = "ncong",
	["tilde.nequiv"] = "approxnotequal",
	["tilde.rev"] = "backsim",
	["tilde.rev.equiv"] = "allequal",
	["tilde.triple"] = "tildetrpl",
	["times.big"] = "bigtimes",
	["times.o"] = "otimes",
	["times.o.l"] = "otimeslhrim",
	["times.o.r"] = "otimesrhrim",
	["times.o.hat"] = "otimeshat",
	["times.o.big"] = "bigotimes",
	["times.div"] = "divideontimes",
	["times.three.l"] = "leftthreetimes",
	["times.three.r"] = "rightthreetimes",
	["times.l"] = "ltimes",
	["times.r"] = "rtimes",
	["times.square"] = "boxtimes",
	["times.triangle"] = "triangletimes",
	["triangle.stroked.t"] = "triangle",
	["triangle.stroked.b"] = "bigtriangledown",
	["triangle.stroked.r"] = "triangleright",
	["triangle.stroked.l"] = "triangleleft",
	["triangle.stroked.bl"] = "lltriangle",
	["triangle.stroked.br"] = "lrtriangle",
	["triangle.stroked.tl"] = "ultriangle",
	["triangle.stroked.tr"] = "urtriangle",
	["triangle.stroked.small.t"] = "vartriangle",
	["triangle.stroked.small.b"] = "triangledown",
	["triangle.stroked.small.r"] = "smalltriangleright",
	["triangle.stroked.small.l"] = "smalltriangleleft",
	["triangle.stroked.nested"] = "whiteinwhitetriangle",
	["triangle.stroked.dot"] = "trianglecdot",
	["triangle.filled.t"] = "bigblacktriangleup",
	["triangle.filled.b"] = "bigblacktriangledown",
	["triangle.filled.r"] = "blacktriangleright",
	["triangle.filled.l"] = "blacktriangleleft",
	["triangle.filled.bl"] = "llblacktriangle",
	["triangle.filled.br"] = "lrblacktriangle",
	["triangle.filled.tl"] = "ulblacktriangle",
	["triangle.filled.tr"] = "urblacktriangle",
	["triangle.filled.small.t"] = "blacktriangle",
	["triangle.filled.small.b"] = "blacktriangledown",
	["triangle.filled.small.r"] = "smallblacktriangleright",
	["triangle.filled.small.l"] = "smallblacktriangleleft",
	["union.arrow"] = "cupleftarrow",
	["union.dot.big"] = "bigcupdot",
	["union.double"] = "Cup",
	["union.minus"] = "uminus",
	["union.or"] = "cupvee",
	["union.plus.big"] = "Elxuplus",
	["union.sq.serif"] = "sqcup",
	["union.sq.big"] = "Elxsqcup",
	["union.sq.double"] = "Sqcup",
	["xor.big"] = "bigoplus",
	["bag.l"] = { "⟅" },
	["bag.r"] = { "⟆" },
	["bracket.l"] = { "[" },
	["bracket.r"] = { "]" },
	["bracket.l.tick.t"] = { "⦍" },
	["bracket.l.tick.b"] = { "⦏" },
	["bracket.r.tick.t"] = { "⦐" },
	["bracket.r.tick.b"] = { "⦎" },
	["bracket.l.stroked"] = { "⟦" },
	["bracket.r.stroked"] = { "⟧" },
	["bracket.t"] = { "⎴" },
	["bracket.b"] = { "⎵" },
	["paren.l"] = { "(" },
	["paren.r"] = { ")" },
	["paren.l.closed"] = { "⦇" },
	["paren.r.closed"] = { "⦈" },
	["paren.l.flat"] = { "⟮" },
	["paren.r.flat"] = { "⟯" },
	["paren.t"] = { "⏜" },
	["paren.b"] = { "⏝" },
	["shell.l"] = { "❲" },
	["shell.r"] = { "❳" },
	["shell.l.stroked"] = { "⟬" },
	["shell.r.stroked"] = { "⟭" },
	["fence.l"] = { "⧘" },
	["fence.r"] = { "⧙" },
	["fence.l.double"] = { "⧚" },
	["fence.r.double"] = { "⧛" },
	["tilde.basic"] = { "~" },
}

local function walk_node(node, ctx)
	local ntype = node:type()
	local text = get_text(node, ctx)

	if ntype == "number" then
		return { { kind = "numexp", num = tonumber(text) } }
	elseif ntype == "letter" then
		return { { kind = "symexp", sym = text } }
	elseif ntype == "ident" then
		if text == "space" then
			return { { kind = "symexp", sym = " " } }
		end
		local mapped = ident_map[text]
		if type(mapped) == "table" then
			return { { kind = "symexp", sym = mapped[1] } }
		elseif mapped then
			return { { kind = "funexp", sym = mapped } }
		elseif #text == 2 and text:match("^%u%u$") and text:sub(1, 1) == text:sub(2, 2) then
			return {
				{ kind = "funexp", sym = "mathbb" },
				{ kind = "explist", exps = { { kind = "symexp", sym = text:sub(1, 1) } } },
			}
		else
			return { { kind = "symexp", sym = text } }
		end
	elseif ntype == "symbol" then
		local mapped = symbol_map[text] or text
		return { { kind = "symexp", sym = mapped } }
	elseif ntype == "shorthand" then
		local mapped = symbol_map[text] or text
		return { { kind = "funexp", sym = mapped } }
	elseif ntype == "string" then
		local str = text:gsub('^"', ""):gsub('"$', "")
		return { { kind = "symexp", sym = str } }
	elseif ntype == "field" then
		local mapped = field_map[text]
		if type(mapped) == "table" then
			return { { kind = "symexp", sym = mapped[1] } }
		elseif mapped then
			return { { kind = "funexp", sym = mapped } }
		else
			return { { kind = "symexp", sym = text } }
		end
	elseif ntype == "escape" then
		local escaped = text:sub(2)
		if escaped == "," or escaped == ";" or escaped == ":" or escaped == "!" then
			return {}
		else
			return { { kind = "symexp", sym = escaped } }
		end
	elseif ntype == "prime" then
		return M.walk_prime(node, ctx)
	elseif ntype == "attach" then
		return M.walk_attach(node, ctx)
	elseif ntype == "fraction" then
		return M.walk_fraction(node, ctx)
	elseif ntype == "call" then
		return M.walk_call(node, ctx)
	elseif ntype == "apply" then
		return M.walk_apply(node, ctx)
	elseif ntype == "group" then
		return M.walk_group(node, ctx)
	elseif ntype == "formula" then
		return M.walk_formula(node, ctx)
	else
		return { { kind = "symexp", sym = text } }
	end
end

function M.walk_formula(formula, ctx)
	local result = {}
	local children = {}
	for child in formula:iter_children() do
		if child:named() then
			table.insert(children, child)
		end
	end

	-- Check if formula contains alignment markers
	local has_align = false
	for _, child in ipairs(children) do
		if child:type() == "align" or child:type() == "linebreak" then
			has_align = true
			break
		end
	end

	if has_align then
		-- Build aligned blockexp: & = column sep, \ = row sep (linebreak node)
		local content_exps = {}
		local i = 1
		while i <= #children do
			local child = children[i]
			local ntype = child:type()

			if ntype == "align" then
				table.insert(content_exps, { kind = "symexp", sym = "&" })
				i = i + 1
			elseif ntype == "linebreak" then
				table.insert(content_exps, { kind = "funexp", sym = "\\" })
				i = i + 1
			else
				local nodes = walk_node(child, ctx)
				for _, n in ipairs(nodes) do
					table.insert(content_exps, n)
				end
				i = i + 1
			end
		end
		return {{
			kind = "blockexp",
			first = { kind = "explist", exps = { { kind = "symexp", sym = "aligned" } } },
			content = { kind = "explist", exps = content_exps },
		}}
	end

	-- No alignment: process normally
	local i = 1
	while i <= #children do
		local child = children[i]
		local ntype = child:type()
		local text = get_text(child, ctx)

		if ntype == "symbol" and (text == "|" or text == "||") then
			local match_nodes = {}
			local depth = 1
			local j = i + 1
			while j <= #children do
				local c = children[j]
				local ct = get_text(c, ctx)
				if c:type() == "symbol" and ct == text then
					depth = depth - 1
					if depth == 0 then
						break
					end
				end
				table.insert(match_nodes, c)
				j = j + 1
			end

			if depth == 0 and #match_nodes > 0 then
				local inner = {}
				for _, n in ipairs(match_nodes) do
					local nodes = walk_node(n, ctx)
					for _, nd in ipairs(nodes) do
						table.insert(inner, nd)
					end
				end
				local fname = text == "|" and "bar" or "Vert"
				table.insert(result, { kind = "funexp", sym = fname })
				table.insert(result, { kind = "explist", exps = inner })
				i = j + 1
			else
				local mapped = symbol_map[text] or text
				table.insert(result, { kind = "symexp", sym = mapped })
				i = i + 1
			end
		else
			local nodes = walk_node(child, ctx)
			for _, n in ipairs(nodes) do
				table.insert(result, n)
			end
			i = i + 1
		end
	end

	return result
end

function M.walk_prime(node, ctx)
	local result = {}
	for child in node:iter_children() do
		if child:named() then
			local nodes = walk_node(child, ctx)
			for _, n in ipairs(nodes) do
				table.insert(result, n)
			end
		end
	end
	-- Count prime chars from the node text (they aren't child nodes)
	local text = get_text(node, ctx)
	local primes = text:gsub("[^']", "")
	if #primes > 0 then
		-- If the parent is an attach with an explicit ^, the prime becomes
		-- part of the base (so f'^2 renders as f'², not f with '2 above).
		-- Otherwise, treat the prime as a standalone superscript.
		local parent = node:parent()
		local has_explicit_hat = false
		if parent and parent:type() == "attach" then
			for child in parent:iter_children() do
				if not child:named() and get_text(child, ctx) == "^" then
					has_explicit_hat = true
					break
				end
			end
		end
		if not has_explicit_hat then
			table.insert(result, { kind = "supexp" })
		end
		table.insert(result, { kind = "symexp", sym = primes })
	end
	return result
end

function M.walk_attach(node, ctx)
	local result = {}
	local last_token = nil
	local base_done = false

	for child in node:iter_children() do
		if not child:named() then
			local text = get_text(child, ctx)
			if text == "_" or text == "^" then
				last_token = text
			end
		else
			if not base_done then
				local base_nodes = walk_node(child, ctx)
				for _, n in ipairs(base_nodes) do
					table.insert(result, n)
				end
				base_done = true
			elseif last_token == "_" then
				table.insert(result, { kind = "subexp" })
				local sub_nodes = walk_node(child, ctx)
				for _, n in ipairs(sub_nodes) do
					table.insert(result, n)
				end
				last_token = nil
			elseif last_token == "^" then
				table.insert(result, { kind = "supexp" })
				local sup_nodes = walk_node(child, ctx)
				for _, n in ipairs(sup_nodes) do
					table.insert(result, n)
				end
				last_token = nil
			end
		end
	end

	return result
end
function M.walk_fraction(node, ctx)
	local result = { { kind = "funexp", sym = "frac" } }
	local parts = {}

	local function drop_outer_parens(nodes)
		local first, last = nodes[1], nodes[#nodes]
		if first and last and first.kind == "parexp" and last.kind == "parexp"
			and #nodes == 1 and first.exp.kind == "explist" and last == first then
			return first.exp.exps
		end
		return nodes
	end

	for child in node:iter_children() do
		if child:named() and child:type() ~= "/" then
			local nodes = walk_node(child, ctx)
			table.insert(parts, drop_outer_parens(nodes))
		end
	end

	table.insert(result, { kind = "explist", exps = parts[1] or {} })
	table.insert(result, { kind = "explist", exps = parts[2] or {} })
	return result
end

function M.walk_call(node, ctx)
	local result = {}
	local func_name = nil
	local args = {}
	local separators = {}
	local pending_sep = nil
	local named_args = {}

	for child in node:iter_children() do
		if child:named() then
			if child:type() == "ident" then
				func_name = get_text(child, ctx)
			elseif child:type() == "field" then
				local raw = get_text(child, ctx)
				func_name = field_map[raw] or raw
			elseif child:type() == "tagged" then
				local tname, tvalue
				for tc in child:iter_children() do
					if tc:type() == "ident" then
						tname = get_text(tc, ctx)
					elseif tc:type() == "formula" then
						tvalue = M.walk_formula(tc, ctx)
					end
				end
				named_args[tname] = tvalue
			elseif child:type() == "formula" then
				local arg_nodes = M.walk_formula(child, ctx)
				if pending_sep then
					table.insert(separators, { type = pending_sep, pos = #args + 1 })
					pending_sep = nil
				end
				table.insert(args, arg_nodes)
			end
		else
			local text = get_text(child, ctx)
			if (text == ";" or text == ",") and #args > 0 then
				pending_sep = (text == ";") and "semicolon" or "comma"
			end
		end
	end

	local mapped = (consumes_args[func_name] and func_name) or ident_map[func_name] or func_name

	if func_name == "op" and #args > 0 then
		local str = extract_string(args[1])
		if str then
			table.insert(result, { kind = "symexp", sym = str })
		end
		return result
	end

	if func_name == "text" and #args > 0 then
		local str = extract_string(args[1])
		if str then
			table.insert(result, { kind = "symexp", sym = str })
		end
		return result
	end

	-- Doubled uppercase: QQ(omega) → mathbb(Q)(omega)
	if #func_name == 2 and func_name:match("^%u%u$") and func_name:sub(1, 1) == func_name:sub(2, 2) then
		local letter = func_name:sub(1, 1)
		table.insert(result, { kind = "funexp", sym = "mathbb" })
		table.insert(result, { kind = "explist", exps = { { kind = "symexp", sym = letter } } })
		local arg_exps = {}
		for _, arg in ipairs(args) do
			for _, n in ipairs(arg) do
				table.insert(arg_exps, n)
			end
		end
		if #arg_exps > 0 then
			table.insert(result, { kind = "parexp", exp = { kind = "explist", exps = arg_exps } })
		end
		return result
	end

	if func_name == "lr" then
		local arg_exps = {}
		for _, arg in ipairs(args) do
			for _, n in ipairs(arg) do
				table.insert(arg_exps, n)
			end
		end
		-- Detect delimiter pairs and wrap content
		if #arg_exps >= 3 then
			local first = arg_exps[1]
			local last = arg_exps[#arg_exps]
			local wrap_kind = nil
			if first.kind == "symexp" and last.kind == "symexp" then
				if (first.sym == "⟨" or first.sym == "⟪") and (last.sym == "⟩" or last.sym == "⟫") then
					wrap_kind = "angexp"
				elseif first.sym == "(" and last.sym == ")" then
					wrap_kind = "parexp"
				elseif first.sym == "[" and last.sym == "]" then
					wrap_kind = "braexp"
				end
			elseif first.kind == "funexp" and last.kind == "funexp" then
				if first.sym == "langle" and last.sym == "rangle" then
					wrap_kind = "angexp"
				elseif first.sym == "(" and last.sym == ")" then
					wrap_kind = "parexp"
				elseif first.sym == "[" and last.sym == "]" then
					wrap_kind = "braexp"
				end
			end
			if wrap_kind then
				local inner = {}
				for i = 2, #arg_exps - 1 do
					table.insert(inner, arg_exps[i])
				end
				return { { kind = wrap_kind, exp = { kind = "explist", exps = inner } } }
			end
		end
		return arg_exps
	end

	if func_name == "mid" then
		local arg_exps = {}
		for _, arg in ipairs(args) do
			for _, n in ipairs(arg) do
				table.insert(arg_exps, n)
			end
		end
		return arg_exps
	end

	if block_fns[func_name] then
		return M.walk_block_call(func_name, args, separators, ctx, named_args)
	end

	if func_name == "frac" then
		table.insert(result, { kind = "funexp", sym = "frac" })
		table.insert(result, { kind = "explist", exps = args[1] or {} })
		table.insert(result, { kind = "explist", exps = args[2] or {} })
		return result
	end
	if func_name == "root" then
		table.insert(result, { kind = "funexp", sym = "root" })
		if #args == 2 then
			table.insert(result, { kind = "explist", exps = args[1] })
			table.insert(result, { kind = "explist", exps = args[2] })
		else
			table.insert(result, { kind = "explist", exps = args[1] or {} })
		end
		return result
	end

	if consumes_args[mapped] then
		table.insert(result, { kind = "funexp", sym = mapped })
		local arg_exps = {}
		for _, arg in ipairs(args) do
			for _, n in ipairs(arg) do
				table.insert(arg_exps, n)
			end
		end
		table.insert(result, { kind = "explist", exps = arg_exps })
		return result
	end

	table.insert(result, { kind = "funexp", sym = mapped })
	local arg_exps = {}
	for _, arg in ipairs(args) do
		for _, n in ipairs(arg) do
			table.insert(arg_exps, n)
		end
	end
	if #arg_exps > 0 then
		table.insert(result, { kind = "parexp", exp = { kind = "explist", exps = arg_exps } })
	end
	return result
end

function M.walk_block_call(func_name, args, separators, ctx, named_args)
	local result = {}
	local block_name = block_fns[func_name]
	local content_exps = {}
	if named_args and named_args.delim then
		local str = extract_string(named_args.delim)
		if str then
			if str == "[" then block_name = "bmatrix"
			elseif str == "|" then block_name = "vmatrix"
			elseif str == "||" then block_name = "Vmatrix"
			elseif str == "{" then block_name = "Bmatrix"
			elseif str == "(" then block_name = "pmatrix"
			end
		end
	end

	if func_name == "binom" or func_name == "vec" or func_name == "cases" then
		-- Each positional argument is a separate row
		for i, arg in ipairs(args) do
			if i > 1 then
				table.insert(content_exps, { kind = "funexp", sym = "\\" })
			end
			for _, n in ipairs(arg) do
				table.insert(content_exps, n)
			end
		end
	else
		-- mat, cases: use comma/semicolon separators
		local sep_idx = 1
		for i, arg in ipairs(args) do
			while sep_idx <= #separators and separators[sep_idx].pos == i do
				if separators[sep_idx].type == "comma" then
					table.insert(content_exps, { kind = "symexp", sym = "&" })
				elseif separators[sep_idx].type == "semicolon" then
					table.insert(content_exps, { kind = "funexp", sym = "\\" })
				end
				sep_idx = sep_idx + 1
			end
			for _, n in ipairs(arg) do
				table.insert(content_exps, n)
			end
		end
	end

	table.insert(result, {
		kind = "blockexp",
		first = { kind = "explist", exps = { { kind = "symexp", sym = block_name } } },
		content = { kind = "explist", exps = content_exps },
	})
	-- Dummy explist to match LaTeX parser's trailing explist
	-- (to_ascii blockexp handler skips one element after blockexp)
	table.insert(result, { kind = "explist", exps = {} })

	return result
end

function M.walk_group(node, ctx)
	local result = {}
	local open_delim = nil
	local close_delim = nil
	local inner = {}

	for child in node:iter_children() do
		if child:named() then
			if child:type() == "formula" then
				inner = M.walk_formula(child, ctx)
			end
		else
			local text = get_text(child, ctx)
			if text == "(" or text == "[" or text == "{" then
				open_delim = text
			elseif text == ")" or text == "]" or text == "}" then
				close_delim = text
			end
		end
	end

	local side = { ["("] = "par", ["["] = "brack", ["{"] = "brace", [")"] = "par", ["]"] = "brack", ["}"] = "brace" }
	local open_side = open_delim and side[open_delim]
	local close_side = close_delim and side[close_delim]
	if open_delim == "{" and close_delim == "}" then
		table.insert(result, { kind = "funexp", sym = "{" })
		for _, n in ipairs(inner) do
			table.insert(result, n)
		end
		table.insert(result, { kind = "funexp", sym = "}" })
	else
		local exp = { kind = "parexp", exp = { kind = "explist", exps = inner } }
		if open_side and close_side and open_side ~= close_side then
			exp.open_side = open_side
			exp.close_side = close_side
		elseif open_side == "brack" or close_side == "brack" then
			exp.kind = "braexp"
		end
		table.insert(result, exp)
	end

	return result
end

function M.walk_apply(node, ctx)
	local result = {}
	local func_name = nil
	local inner = {}
	local open_delim = nil
	local close_delim = nil

	for child in node:iter_children() do
		if child:named() then
			if child:type() == "ident" or child:type() == "letter" then
				func_name = get_text(child, ctx)
			elseif child:type() == "field" then
				local raw = get_text(child, ctx)
				func_name = field_map[raw] or raw
			elseif child:type() == "formula" then
				inner = M.walk_formula(child, ctx)
			end
		else
			local text = get_text(child, ctx)
			if text == "(" or text == "[" then
				open_delim = text
			elseif text == ")" or text == "]" then
				close_delim = text
			end
		end
	end

	if func_name then
		local mapped = ident_map[func_name]
		if mapped then
			table.insert(result, { kind = "funexp", sym = mapped })
		elseif #func_name == 2 and func_name:match("^%u%u$") and func_name:sub(1, 1) == func_name:sub(2, 2) then
			table.insert(result, { kind = "funexp", sym = "mathbb" })
			table.insert(result, { kind = "explist", exps = { { kind = "symexp", sym = func_name:sub(1, 1) } } })
		else
			table.insert(result, { kind = "symexp", sym = func_name })
		end
	end

	if open_delim == "[" then
		table.insert(result, { kind = "braexp", exp = { kind = "explist", exps = inner } })
	else
		table.insert(result, { kind = "parexp", exp = { kind = "explist", exps = inner } })
	end
	return result
end

function M.parse_math_node(math_node, ctx)
	for child in math_node:iter_children() do
		if child:named() and child:type() == "formula" then
			local nodes = M.walk_formula(child, ctx)
			return { kind = "explist", exps = nodes, lnum = 1 }
		end
	end
	return { kind = "explist", exps = {}, lnum = 1 }
end

return M

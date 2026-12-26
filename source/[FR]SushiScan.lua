SushiScan = Parser:new("SushiScan", "https://sushiscan.net", "FRA", "SUSHISCANFRA", 1)

SushiScan.Filters = {
	{
		Name = "Genre",
		Type = "check",
		Tags = {
			"Action",
			"Aventure",
			"Biographique",
			"Comédie",
			"Crossover",
			"Documentaire",
			"Drame",
			"Ecchi",
			"Erotique",
			"Fantastique",
			"Fantasy",
			"Furyo",
			"Gekiga",
			"Histoires courtes",
			"Historique",
			"Horreur",
			"Isekai",
			"Mature",
			"Mystère",
			"Nekketsu",
			"Polar",
			"Psychologique",
			"Romance",
			"School-Life",
			"Science-Fantasy",
			"Science-Fiction",
			"Shôjo-aï",
			"Shônen-aï",
			"Slice of Life",
			"Sport",
			"Surnaturel",
			"Thriller",
			"Tournois",
			"Tragique",
			"Yonkoma"
		}
	},
	{
		Name = "Statut",
		Type = "radio",
		Tags = { "Tout", "En Cours", "Terminé", "Abandonné", "En Pause" },
		Default = "Tout"
	},
	{
		Name = "Type",
		Type = "radio",
		Tags = {
			"Tout",
			"Manga",
			"Manhwa",
			"Manhua",
			"Comics",
			"Novel",
			"Fanfiction",
			"BD",
			"Global-Manga",
			"Artbook",
			"Anime-Comics",
			"Guidebook"
		},
		Default = "Tout"
	},
	{
		Name = "Trier par",
		Type = "radio",
		Tags = { "Defaut", "A-Z", "Z-A", "Mise à jour", "Date d'ajout", "Popularité" },
		Default = "Defaut"
	}
}

SushiScan.Genres = {
	["Action"] = "3",
	["Aventure"] = "12",
	["Biographique"] = "165",
	["Comédie"] = "13",
	["Crossover"] = "267",
	["Documentaire"] = "4116",
	["Drame"] = "4",
	["Ecchi"] = "43",
	["Erotique"] = "96",
	["Fantastique"] = "5",
	["Fantasy"] = "32",
	["Furyo"] = "2455",
	["Gekiga"] = "3727",
	["Histoires courtes"] = "93",
	["Historique"] = "24",
	["Horreur"] = "6",
	["Isekai"] = "639",
	["Mature"] = "7",
	["Mystère"] = "8",
	["Nekketsu"] = "764",
	["Polar"] = "3251",
	["Psychologique"] = "20",
	["Romance"] = "26",
	["School-Life"] = "16",
	["Science-Fantasy"] = "3443",
	["Science-Fiction"] = "37",
	["Shôjo-aï"] = "173",
	["Shônen-aï"] = "599",
	["Slice of Life"] = "28",
	["Sport"] = "18",
	["Surnaturel"] = "9",
	["Thriller"] = "79",
	["Tournois"] = "305",
	["Tragique"] = "10",
	["Yonkoma"] = "819"
}

SushiScan.Statuses = {
	["Tout"] = "",
	["En Cours"] = "ongoing",
	["Terminé"] = "completed",
	["Abandonné"] = "hiatus",
	["En Pause"] = "en pause"
}

SushiScan.Types = {
	["Tout"] = "",
	["Manga"] = "manga",
	["Manhwa"] = "manhwa",
	["Manhua"] = "manhua",
	["Comics"] = "comic",
	["Novel"] = "light-novel",
	["Fanfiction"] = "fanfiction",
	["BD"] = "bande-dessinée",
	["Global-Manga"] = "global-manga",
	["Artbook"] = "artbook",
	["Anime-Comics"] = "anime-comics",
	["Guidebook"] = "guidebook"
}

SushiScan.Orders = {
	["Defaut"] = "",
	["A-Z"] = "title",
	["Z-A"] = "titlereverse",
	["Mise à jour"] = "update",
	["Date d'ajout"] = "latest",
	["Popularité"] = "popular"
}

local function stringify(string)
	return string:gsub(
		"&#([^;]-);",
		function(a)
			local number = tonumber("0" .. a) or tonumber(a)
			return number and u8c(number) or "&#" .. a .. ";"
		end
	):gsub(
		"&([^;]-);",
		function(a)
			return HTML_entities and HTML_entities[a] and u8c(HTML_entities[a]) or "&" .. a .. ";"
		end
	)
end

local function urlencode(str)
	return str:gsub(
		"([^%w%-%._~])",
		function(c)
			return string.format("%%%02X", string.byte(c))
		end
	)
end

local function downloadContent(link)
	local f = {}
	Threads.insertTask(
		f,
		{
			Type = "StringRequest",
			Link = link,
			Table = f,
			Index = "text",
			Header1 = "Referer: " .. SushiScan.Link .. "/"
		}
	)
	while Threads.check(f) do
		coroutine.yield(false)
	end
	return f.text or ""
end

function SushiScan:getManga(link, dt)
	local content = downloadContent(link)
	dt.NoPages = true
	local added = 0
	for MangaLink, Name, ImageLink in content:gmatch(
		'<div class="bsx">%s*<a href="([^"]+)" title="([^"]*)">.-<img src="([^"]+)"'
	) do
		dt[#dt + 1] = CreateManga(
			stringify(Name:gsub("^%s+", ""):gsub("%s+$", "")),
			MangaLink,
			{ Link = ImageLink:gsub("%%", "%%%%"), Header1 = "Referer: " .. self.Link .. "/" },
			self.ID,
			MangaLink
		)
		dt.NoPages = false
		added = added + 1
		if added % 15 == 0 then
			coroutine.yield(false)
		end
	end
end

function SushiScan:getPopularManga(page, dt)
	self:getManga(self.Link .. "/catalogue/?order=popular&page=" .. page, dt)
end

function SushiScan:getLatestManga(page, dt)
	self:getManga(self.Link .. "/catalogue/?order=update&page=" .. page, dt)
end

function SushiScan:getAZManga(page, dt)
	self:getManga(self.Link .. "/catalogue/?order=title&page=" .. page, dt)
end

function SushiScan:searchManga(search, page, dt, tags)
	local params = {}
	if tags then
		local genres = tags["Genre"]
		if genres then
			for _, name in ipairs(genres) do
				local id = self.Genres[name]
				if id then
					params[#params + 1] = "genre%5B%5D=" .. id
				end
			end
		end
		local status = self.Statuses[tags["Statut"]]
		if status and status ~= "" then
			params[#params + 1] = "status=" .. urlencode(status)
		end
		local mangaType = self.Types[tags["Type"]]
		if mangaType and mangaType ~= "" then
			params[#params + 1] = "type=" .. urlencode(mangaType)
		end
		local order = self.Orders[tags["Trier par"]]
		if order and order ~= "" then
			params[#params + 1] = "order=" .. urlencode(order)
		end
	end
	if search and search ~= "" then
		table.insert(params, 1, "s=" .. search)
	end
	params[#params + 1] = "page=" .. page
	self:getManga(self.Link .. "/catalogue/?" .. table.concat(params, "&"), dt)
end

function SushiScan:getChapters(manga, dt)
	local content = downloadContent(manga.Link)
	local description = content:match('<meta property="og:description" content="([^"]*)"')
		or content:match('<meta name="description" content="([^"]*)"')
		or ""
	dt.Description = stringify(description)
	local list = content:match('id="chapterlist"(.-)</ul>') or content
	local t = {}
	for Link, Name in list:gmatch(
		'<li data%-num="[^"]*"[^>]*>.-<div class="eph%-num">%s*<a href="([^"]+)">%s*<span class="chapternum">%s*([^<]-)%s*</span>'
	) do
		t[#t + 1] = {
			Name = stringify(Name:gsub("^%s+", ""):gsub("%s+$", "")),
			Link = Link,
			Pages = {},
			Manga = manga
		}
	end
	for i = #t, 1, -1 do
		dt[#dt + 1] = t[i]
		if (#t - i + 1) % 50 == 0 then
			coroutine.yield(false)
		end
	end
end

function SushiScan:prepareChapter(chapter, dt)
	local content = downloadContent(chapter.Link)
	local block = content:match("ts_reader%.run%((%b{})%)") or ""
	local images = block:match('"images":%s*(%b[])') or ""
	for Link in images:gmatch('"([^"]+)"') do
		dt[#dt + 1] = {
			Link = Link:gsub("\\/", "/"):gsub("%%", "%%%%"),
			Header1 = "Referer: " .. chapter.Link
		}
		if #dt % 20 == 0 then
			coroutine.yield(false)
		end
	end
end

function SushiScan:loadChapterPage(link, dt)
	dt.Link = link
end

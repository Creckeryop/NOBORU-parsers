ZonaTMO = Parser:new("ZonaTMO", "https://zonatmo.net", "ESP", "ZONATMOESP", 1)

ZonaTMO.Disabled = decode_json == nil --Reason: requires decode_json

ZonaTMO.Filters = {
	{
		Name = "Género",
		Type = "check",
		Tags = {
			"Acción",
			"Academia",
			"Animación",
			"Apocalíptico",
			"Artes Marciales",
			"Aventura",
			"Boys Love",
			"Ciberpunk",
			"Ciencia Ficción",
			"Comedia",
			"Crimen",
			"Demonios",
			"Deporte",
			"Drama",
			"Ecchi",
			"Extranjero",
			"Familia",
			"Fantasia",
			"Género Bender",
			"Girls Love",
			"Gore",
			"Guerra",
			"Harem",
			"Historia",
			"Horror",
			"Magia",
			"Mecha",
			"Militar",
			"Misterio",
			"Musica",
			"Niños",
			"Parodia",
			"Policiaco",
			"Psicológico",
			"Realidad",
			"Realidad Virtual",
			"Reencarnación",
			"Recuentos de la vida",
			"Romance",
			"Samurái",
			"Sistema de Niveles",
			"Sobrenatural",
			"Superpoderes",
			"Supervivencia",
			"Telenovela",
			"Thriller",
			"Tragedia",
			"Vampiros",
			"Venganza",
			"Vida Escolar"
		}
	},
	{
		Name = "Estado",
		Type = "radio",
		Tags = { "Todos", "Publicándose", "Finalizado", "Cancelado", "Pausado", "En curso" },
		Default = "Todos"
	},
	{
		Name = "Tipo",
		Type = "radio",
		Tags = { "Todos", "Manga", "Manhwa", "Manhua", "Novela", "Doujinshi", "OEL" },
		Default = "Todos"
	},
	{
		Name = "Demografía",
		Type = "radio",
		Tags = { "Todos", "Shounen", "Shoujo", "Seinen", "Josei", "Kodomo" },
		Default = "Todos"
	},
	{
		Name = "Ordenar por",
		Type = "radio",
		Tags = { "Valorados", "Actualizados", "Recientes", "A-Z" },
		Default = "Valorados"
	}
}

ZonaTMO.Genres = {
	["Acción"] = "2",
	["Academia"] = "12915",
	["Animación"] = "6198",
	["Apocalíptico"] = "861",
	["Artes Marciales"] = "26",
	["Aventura"] = "3",
	["Boys Love"] = "103",
	["Ciberpunk"] = "356",
	["Ciencia Ficción"] = "21",
	["Comedia"] = "4",
	["Crimen"] = "41",
	["Demonios"] = "88",
	["Deporte"] = "37",
	["Drama"] = "15",
	["Ecchi"] = "32",
	["Extranjero"] = "1168",
	["Familia"] = "1027",
	["Fantasia"] = "5",
	["Género Bender"] = "183",
	["Girls Love"] = "22",
	["Gore"] = "181",
	["Guerra"] = "1109",
	["Harem"] = "8",
	["Historia"] = "81",
	["Horror"] = "82",
	["Magia"] = "6",
	["Mecha"] = "144",
	["Militar"] = "342",
	["Misterio"] = "40",
	["Musica"] = "403",
	["Niños"] = "219",
	["Parodia"] = "820",
	["Policiaco"] = "111",
	["Psicológico"] = "36",
	["Realidad"] = "147",
	["Realidad Virtual"] = "27",
	["Reencarnación"] = "60",
	["Recuentos de la vida"] = "33",
	["Romance"] = "16",
	["Samurái"] = "99",
	["Sistema de Niveles"] = "12868",
	["Sobrenatural"] = "7",
	["Superpoderes"] = "116",
	["Supervivencia"] = "112",
	["Telenovela"] = "470",
	["Thriller"] = "49",
	["Tragedia"] = "46",
	["Vampiros"] = "345",
	["Venganza"] = "12891",
	["Vida Escolar"] = "23"
}

ZonaTMO.Statuses = {
	["Publicándose"] = "12",
	["Finalizado"] = "19",
	["Cancelado"] = "198",
	["Pausado"] = "174",
	["En curso"] = "12856"
}

ZonaTMO.Types = {
	["Manga"] = "14",
	["Manhwa"] = "87",
	["Manhua"] = "31",
	["Novela"] = "214",
	["Doujinshi"] = "207",
	["OEL"] = "976"
}

ZonaTMO.Demographies = {
	["Shounen"] = "13",
	["Shoujo"] = "20",
	["Seinen"] = "45",
	["Josei"] = "55",
	["Kodomo"] = "633"
}

ZonaTMO.Orders = {
	["Valorados"] = { "score", "desc" },
	["Actualizados"] = { "last_chapter_date", "desc" },
	["Recientes"] = { "manga_id", "desc" },
	["A-Z"] = { "title", "asc" }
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
			Index = "string",
			Header1 = "Accept: application/json",
			Header2 = "Referer: " .. ZonaTMO.Link .. "/"
		}
	)
	while Threads.check(f) do
		coroutine.yield(false)
	end
	return f.string or ""
end

local function decodeResponse(link)
	local content = downloadContent(link)
	if content == "" then
		return nil
	end
	local ok, data = pcall(decode_json, content)
	if not ok or type(data) ~= "table" or data.error then
		return nil
	end
	local payload = data.data
	if type(payload) ~= "table" then
		return nil
	end
	return payload
end

local function api(path)
	return ZonaTMO.Link .. "/wp-api/api" .. path
end

function ZonaTMO:getMangaList(link, dt)
	local data = decodeResponse(link)
	dt.NoPages = true
	if not data then
		return
	end
	local items = data.items or {}
	local added = 0
	for _, item in ipairs(items) do
		if item.slug and item.title then
			local cover = item.cover or ""
			if cover:sub(1, 1) == "/" then
				cover = self.Link .. "/wp-content/uploads" .. cover
			elseif cover ~= "" and not cover:match("^https?://") then
				cover = self.Link .. "/wp-content/uploads/" .. cover
			end
			dt[#dt + 1] = CreateManga(
				stringify(item.title),
				item.slug,
				cover:gsub("%%", "%%%%"),
				self.ID,
				self.Link .. "/manga/" .. item.slug
			)
			added = added + 1
			if added % 15 == 0 then
				coroutine.yield(false)
			end
		end
	end
	local pagination = data.pagination
	if pagination then
		dt.NoPages = not pagination.has_next
	elseif added > 0 then
		dt.NoPages = false
	end
end

function ZonaTMO:getPopularManga(page, dt)
	self:getMangaList(
		api("/tops/views/yesterday?page=" .. page .. "&postsPerPage=20&orderBy=views&order=desc&is_red=0"),
		dt
	)
end

function ZonaTMO:getLatestManga(page, dt)
	self:getMangaList(
		api("/listing/manga?page=" .. page .. "&postsPerPage=20&orderBy=last_chapter_date&order=desc&is_red=0"),
		dt
	)
end

function ZonaTMO:getAZManga(page, dt)
	self:getMangaList(
		api("/listing/manga?page=" .. page .. "&postsPerPage=20&orderBy=title&order=asc&is_red=0"),
		dt
	)
end

function ZonaTMO:searchManga(search, page, dt, tags)
	local params = {
		"page=" .. page,
		"postsPerPage=20",
		"is_red=0"
	}
	local orderBy = "score"
	local order = "desc"
	if tags then
		local genres = tags["Género"]
		if genres and #genres > 0 then
			local ids = {}
			for _, name in ipairs(genres) do
				local id = self.Genres[name]
				if id then
					ids[#ids + 1] = id
				end
			end
			if #ids > 0 then
				params[#params + 1] = "genres=" .. table.concat(ids, ",")
				params[#params + 1] = "genres_mode=any"
			end
		end
		local statusId = self.Statuses[tags["Estado"]]
		if statusId then
			params[#params + 1] = "status=" .. statusId
		end
		local typeId = self.Types[tags["Tipo"]]
		if typeId then
			params[#params + 1] = "type=" .. typeId
		end
		local demographyId = self.Demographies[tags["Demografía"]]
		if demographyId then
			params[#params + 1] = "demography=" .. demographyId
		end
		local ord = self.Orders[tags["Ordenar por"]]
		if ord then
			orderBy = ord[1]
			order = ord[2]
		end
	end
	params[#params + 1] = "orderBy=" .. orderBy
	params[#params + 1] = "order=" .. order
	if search and search ~= "" then
		params[#params + 1] = "search=" .. urlencode(search)
	end
	self:getMangaList(api("/listing/manga?" .. table.concat(params, "&")), dt)
end

function ZonaTMO:getChapters(manga, dt)
	local info = decodeResponse(api("/single/manga/" .. manga.Link .. "?is_red=0"))
	if info and info.overview then
		dt.Description = stringify(info.overview:gsub("<[^>]+>", ""))
	end
	local page = 1
	local added = 0
	while true do
		local data = decodeResponse(
			api(
				"/single/manga/"
					.. manga.Link
					.. "/chapters?page="
					.. page
					.. "&postsPerPage=25&order=asc&is_red=0"
			)
		)
		if not data or not data.items or #data.items == 0 then
			break
		end
		for _, item in ipairs(data.items) do
			if item.slug then
				local num = tostring(item.chapter_number or "")
				num = num:gsub("(%..-)0+$", "%1"):gsub("%.$", "")
				local name = "Capítulo"
				if num ~= "" then
					name = name .. " " .. num
				elseif item.title and item.title ~= "" then
					name = item.title
				end
				dt[#dt + 1] = {
					Name = stringify(name),
					Link = item.slug,
					Pages = {},
					Manga = manga
				}
				added = added + 1
				if added % 25 == 0 then
					coroutine.yield(false)
				end
			end
		end
		local pagination = data.pagination
		if not (pagination and pagination.has_next) then
			break
		end
		page = page + 1
		coroutine.yield(false)
	end
end

function ZonaTMO:prepareChapter(chapter, dt)
	local data = decodeResponse(
		api("/single/manga/" .. chapter.Manga.Link .. "/" .. chapter.Link .. "?is_red=0")
	)
	if not data or not data.chapter then
		return
	end
	local chapterData = data.chapter
	local jit = chapterData.jit
	local images = chapterData.images
	if not jit or type(images) ~= "table" then
		return
	end
	table.sort(
		images,
		function(a, b)
			return (tonumber(a.page_number) or 0) < (tonumber(b.page_number) or 0)
		end
	)
	local base = "https://cdn.zonatmo.to/manga/" .. jit .. "/"
	for _, image in ipairs(images) do
		if image.image_url then
			dt[#dt + 1] = (base .. image.image_url):gsub("%%", "%%%%")
			if #dt % 20 == 0 then
				coroutine.yield(false)
			end
		end
	end
end

function ZonaTMO:loadChapterPage(link, dt)
	dt.Link = link
end

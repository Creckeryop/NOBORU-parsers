MangaWorld = Parser:new("MangaWorld", "https://www.mangaworld.me", "ITA", "MANGAWORLDIT", 1)

-- Slug contract (mangaworld):
-- Manga.Link = <id>/<slug> (no leading slash)
--   1892/the-beginning-after-the-end
--   1708/one-piece
--   2906/99-reinforced-wooden-stick
-- Chapter.Link = <id>/<slug>/read/<chapterId>
--   1892/the-beginning-after-the-end/read/6b30fac2c9d735eddb0fd123

MangaWorld.Tags = {
	"Adulti",
	"Arti Marziali",
	"Avventura",
	"Azione",
	"Commedia",
	"Doujinshi",
	"Drammatico",
	"Ecchi",
	"Fantasy",
	"Gender Bender",
	"Harem",
	"Hentai",
	"Horror",
	"Josei",
	"Lolicon",
	"Maturo",
	"Mecha",
	"Mistero",
	"Psicologico",
	"Romantico",
	"Sci-fi",
	"Scolastico",
	"Seinen",
	"Shotacon",
	"Shoujo",
	"Shoujo Ai",
	"Shounen",
	"Shounen Ai",
	"Slice of Life",
	"Smut",
	"Soprannaturale",
	"Sport",
	"Storico",
	"Tragico",
	"Yaoi",
	"Yuri"
}
MangaWorld.TagValues = {
	["Adulti"] = "adulti",
	["Arti Marziali"] = "arti-marziali",
	["Avventura"] = "avventura",
	["Azione"] = "azione",
	["Commedia"] = "commedia",
	["Doujinshi"] = "doujinshi",
	["Drammatico"] = "drammatico",
	["Ecchi"] = "ecchi",
	["Fantasy"] = "fantasy",
	["Gender Bender"] = "gender-bender",
	["Harem"] = "harem",
	["Hentai"] = "hentai",
	["Horror"] = "horror",
	["Josei"] = "josei",
	["Lolicon"] = "lolicon",
	["Maturo"] = "maturo",
	["Mecha"] = "mecha",
	["Mistero"] = "mistero",
	["Psicologico"] = "psicologico",
	["Romantico"] = "romantico",
	["Sci-fi"] = "sci-fi",
	["Scolastico"] = "scolastico",
	["Seinen"] = "seinen",
	["Shotacon"] = "shotacon",
	["Shoujo"] = "shoujo",
	["Shoujo Ai"] = "shoujo-ai",
	["Shounen"] = "shounen",
	["Shounen Ai"] = "shounen-ai",
	["Slice of Life"] = "slice-of-life",
	["Smut"] = "smut",
	["Soprannaturale"] = "soprannaturale",
	["Sport"] = "sport",
	["Storico"] = "storico",
	["Tragico"] = "tragico",
	["Yaoi"] = "yaoi",
	["Yuri"] = "yuri"
}

local function stringify(string)
	return string:gsub(
		"&#([^;]-);",
		function(a)
			local number = tonumber("0" .. a) or tonumber(a)
			return number and u8c(number) or "&#" .. a .. ";"
		end
	):gsub(
		"&(.-);",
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
			Index = "text"
		}
	)
	while Threads.check(f) do
		coroutine.yield(false)
	end
	return f.text or ""
end

local function cleanName(name)
	return stringify(name):gsub("<[^>]+>", ""):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
end

local function getMangaList(self, content, page, dt)
	dt.NoPages = true
	local maxPage = 0
	local added = 0
	for p in content:gmatch("page=(%d+)") do
		p = tonumber(p)
		if p and p > maxPage then
			maxPage = p
		end
	end
	for Block in content:gmatch('<article class="card[^"]*">(.-)</article>') do
		local Link = Block:match('<a class="card%-cover" href="([^"]+)"')
		local Cover = Block:match('<a class="card%-cover"[^>]*>%s*<img[^>]-src="([^"]+)"')
		local Name = Block:match('<h3 class="card%-title"><a[^>]*>(.-)</a>')
		if Link and Cover and Name then
			local relative = Link:match("^https?://[^/]+/manga/(.*)$") or Link:match("^/manga/(.*)$") or Link
			dt[#dt + 1] = CreateManga(
				cleanName(Name),
				relative,
				stringify(Cover):gsub("%%", "%%%%"):gsub(" ", "%%%%20"),
				self.ID,
				self.Link .. "/manga/" .. relative
			)
			added = added + 1
			if added % 20 == 0 then
				coroutine.yield(false)
			end
		end
	end
	if maxPage > 0 then
		dt.NoPages = added == 0 or page >= maxPage
	else
		dt.NoPages = true
	end
end

function MangaWorld:getLatestManga(page, dt)
	local link = page > 1 and (self.Link .. "/?page=" .. page) or (self.Link .. "/")
	getMangaList(self, downloadContent(link), page, dt)
end

function MangaWorld:getPopularManga(page, dt)
	local link = self.Link .. "/archive?sort=most_read" .. (page > 1 and ("&page=" .. page) or "")
	getMangaList(self, downloadContent(link), page, dt)
end

function MangaWorld:searchManga(search, page, dt)
	local link = self.Link .. "/archive?keyword=" .. urlencode(search) .. (page > 1 and ("&page=" .. page) or "")
	getMangaList(self, downloadContent(link), page, dt)
end

function MangaWorld:getTagManga(page, dt, tag)
	local slug = self.TagValues[tag]
	if not slug then
		return
	end
	local link = self.Link .. "/archive?genre=" .. slug .. (page > 1 and ("&page=" .. page) or "")
	getMangaList(self, downloadContent(link), page, dt)
end

function MangaWorld:getChapters(manga, dt)
	local content = downloadContent(self.Link .. "/manga/" .. manga.Link)
	local description = content:match('<p class="manga%-plot">(.-)</p>') or ""
	if description ~= "" then
		description = description:gsub("<br%s*/?>", "\n"):gsub("<[^>]+>", "")
		dt.Description = cleanName(description)
	end
	local t = {}
	for Link, Name in content:gmatch('<a class="ch" href="([^"]+)"[^>]*>%s*<span class="ch%-label"><span class="ch%-name">(.-)</span>') do
		Link = Link:gsub("%?.*$", "")
		local relative = Link:match("^https?://[^/]+/manga/(.*)$") or Link:match("^/manga/(.*)$") or Link
		t[#t + 1] = {
			Name = cleanName(Name),
			Link = relative,
			Pages = {},
			Manga = manga
		}
		if #t % 50 == 0 then
			coroutine.yield(false)
		end
	end
	for i = #t, 1, -1 do
		dt[#dt + 1] = t[i]
	end
end

function MangaWorld:prepareChapter(chapter, dt)
	local content = downloadContent(self.Link .. "/manga/" .. chapter.Link)
	local added = 0
	for Link in content:gmatch('<img[^>]-src="(https://cdn%.mangaworld%.me/chapters/[^"]+)"') do
		dt[#dt + 1] = stringify(Link):gsub("%%", "%%%%")
		added = added + 1
		if added % 20 == 0 then
			coroutine.yield(false)
		end
	end
end

function MangaWorld:loadChapterPage(link, dt)
	dt.Link = {
		Link = link,
		Header1 = "Referer: " .. self.Link .. "/"
	}
end

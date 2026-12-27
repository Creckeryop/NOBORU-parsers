OceComic = Parser:new("OceComic", "https://ocecomic.com", "ENG", "OCECOMIC", 1)

-- Slug contract (ocecomic):
-- Manga.Link = <id>/<slug> (no leading slash; id is zero-padded 6 digits)
--   049425/animosity-the-rise
--   090663/monsterverse-declassified
--   100857/skinwalker
--   963928/crossed
-- Chapter.Link = <id>/<issue>
--   100857/1
--   100857/4

OceComic.Tags = {
	"Action",
	"Adventure",
	"Alien",
	"Anthology",
	"Apocalyptic",
	"Children",
	"Comedy",
	"Crime",
	"Drama",
	"Dystopia",
	"Fantasy",
	"Game",
	"Heroine",
	"Historical",
	"Horror",
	"Kingdom",
	"Literature",
	"Mature",
	"Military",
	"Monster",
	"Mystery",
	"Mythology",
	"Occult",
	"Political",
	"Robot",
	"Romance",
	"Sci-Fi",
	"Slice of Life",
	"Space",
	"Spy",
	"Superhero",
	"Supernatural",
	"Suspense",
	"Thriller",
	"Vampire",
	"War",
	"Western",
	"Zombie"
}
OceComic.TagValues = {
	["Action"] = "action",
	["Adventure"] = "adventure",
	["Alien"] = "alien",
	["Anthology"] = "anthology",
	["Apocalyptic"] = "apocalyptic",
	["Children"] = "children",
	["Comedy"] = "comedy",
	["Crime"] = "crime",
	["Drama"] = "drama",
	["Dystopia"] = "dystopia",
	["Fantasy"] = "fantasy",
	["Game"] = "game",
	["Heroine"] = "heroine",
	["Historical"] = "historical",
	["Horror"] = "horror",
	["Kingdom"] = "kingdom",
	["Literature"] = "literature",
	["Mature"] = "mature",
	["Military"] = "military",
	["Monster"] = "monster",
	["Mystery"] = "mystery",
	["Mythology"] = "mythology",
	["Occult"] = "occult",
	["Political"] = "political",
	["Robot"] = "robot",
	["Romance"] = "romance",
	["Sci-Fi"] = "sci-fi",
	["Slice of Life"] = "slice-of-life",
	["Space"] = "space",
	["Spy"] = "spy",
	["Superhero"] = "superhero",
	["Supernatural"] = "supernatural",
	["Suspense"] = "suspense",
	["Thriller"] = "thriller",
	["Vampire"] = "vampire",
	["War"] = "war",
	["Western"] = "western",
	["Zombie"] = "zombie"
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

local function cleanText(text)
	return stringify(text):gsub("<br%s*/?>", "\n"):gsub("<[^>]+>", ""):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
end

local function splitBlocks(content, marker)
	local blocks = {}
	local pos = 1
	local startPos = content:find(marker, pos, true)
	while startPos do
		local nextPos = content:find(marker, startPos + #marker, true)
		blocks[#blocks + 1] = content:sub(startPos + #marker, (nextPos or (#content + 1)) - 1)
		startPos = nextPos
	end
	return blocks
end

local function getMangaList(self, content, page, dt)
	dt.NoPages = true
	local maxPage = 0
	local added = 0
	local select = content:match('<select name="page">(.-)</select>')
	if select then
		for p in select:gmatch('<option value="(%d+)"') do
			p = tonumber(p)
			if p and p > maxPage then
				maxPage = p
			end
		end
	end
	for _, Block in ipairs(splitBlocks(content, '<div class="item">')) do
		local Link = Block:match('<figure>.-href="[^"]*/comic/([^"#]+)"')
		local Cover = Block:match('<figure>.-<img[^>]-src="([^"]+)"')
		local Name = Block:match('<h2><a[^>]-title="([^"]*)"') or Block:match('<h2><a[^>]*>(.-)</a>')
		if Link and Cover and Name and Name ~= "" then
			dt[#dt + 1] = CreateManga(
				cleanText(Name),
				Link,
				stringify(Cover):gsub("%%", "%%%%"):gsub(" ", "%%%%20"),
				self.ID,
				self.Link .. "/comic/" .. Link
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

function OceComic:getLatestManga(page, dt)
	local link = page > 1 and (self.Link .. "/comic/all/latest/page/" .. page) or (self.Link .. "/comic")
	getMangaList(self, downloadContent(link), page, dt)
end

function OceComic:getPopularManga(page, dt)
	local link = page > 1 and (self.Link .. "/comic/all/popular/page/" .. page) or (self.Link .. "/comic/all/popular")
	getMangaList(self, downloadContent(link), page, dt)
end

function OceComic:searchManga(search, page, dt)
	local link = self.Link .. "/search/" .. urlencode(search)
	if page > 1 then
		link = link .. "/latest/page/" .. page
	end
	getMangaList(self, downloadContent(link), page, dt)
end

function OceComic:getTagManga(page, dt, tag)
	local slug = self.TagValues[tag]
	if not slug then
		return
	end
	local link = self.Link .. "/comic/" .. slug
	if page > 1 then
		link = link .. "/latest/page/" .. page
	end
	getMangaList(self, downloadContent(link), page, dt)
end

function OceComic:getChapters(manga, dt)
	local content = downloadContent(self.Link .. "/comic/" .. manga.Link)
	local description = content:match('<div class="about">%s*(.-)%s*</div>') or ""
	if description ~= "" then
		dt.Description = cleanText(description)
	end
	local added = 0
	for Link, Name in content:gmatch('<a class="issue%-link" href="([^"]+)">%s*(.-)%s*</a>') do
		Link = Link:gsub("#.*$", "")
		local relative = Link:match("^https?://[^/]+/comic/(.*)$") or Link:match("^/comic/(.*)$")
		if relative then
			dt[#dt + 1] = {
				Name = cleanText(Name),
				Link = relative,
				Pages = {},
				Manga = manga
			}
			added = added + 1
			if added % 50 == 0 then
				coroutine.yield(false)
			end
		end
	end
end

function OceComic:prepareChapter(chapter, dt)
	local content = downloadContent(self.Link .. "/comic/" .. chapter.Link)
	local added = 0
	for Link in content:gmatch('<figure id="%d+">%s*<img[^>]-%ssrc="([^"]+)"') do
		dt[#dt + 1] = stringify(Link):gsub("%%", "%%%%")
		added = added + 1
		if added % 20 == 0 then
			coroutine.yield(false)
		end
	end
end

function OceComic:loadChapterPage(link, dt)
	dt.Link = {
		Link = link,
		Header1 = "Referer: " .. self.Link .. "/"
	}
end

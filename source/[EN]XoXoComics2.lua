XoXoComics2 = Parser:new("XoXoComics", "https://xoxocomic.com", "ENG", "XOXOCEN2", 1)

-- Slug contract (xoxocomic):
-- Manga.Link = slug from /comic/<slug> (no leading slash or .html)
--   spawn
--   batman-robin-eternal
--   return-of-the-living-dead-halflife-2026
--   absolute-batman-beyond-ark-m-2026
--   b.p.r.d.-hell-on-earth-exorcism
--   b-p-r-d-hell-on-earth-2011
-- Chapter.Link = /comic/<slug>/issue-<N>
--   /comic/batman-robin-eternal/issue-26
--   /comic/return-of-the-living-dead-halflife-2026/issue-1

XoXoComics2.Tags = {
	"Action",
	"Adventure",
	"Anthology",
	"Anthropomorphic",
	"Biography",
	"Children",
	"Comedy",
	"Crime",
	"Drama",
	"Family",
	"Fantasy",
	"Fighting",
	"Graphic Novels",
	"Historical",
	"Horror",
	"Leading Ladies",
	"LGBTQ",
	"Literature",
	"Manga",
	"Martial Arts",
	"Military",
	"Mini-Series",
	"Movies & TV",
	"Music",
	"Mystery",
	"Mythology",
	"Personal",
	"Political",
	"Post-Apocalyptic",
	"Psychological",
	"Pulp",
	"Religious",
	"Robots",
	"Romance",
	"School Life",
	"Sci-Fi",
	"Slice of Life",
	"Sport",
	"Spy",
	"Superhero",
	"Supernatural",
	"Suspense",
	"Teen",
	"Thriller",
	"Vampires",
	"Video Games",
	"War",
	"Western",
	"Zombies"
}
XoXoComics2.TagValues = {
	["Action"] = "action-comic",
	["Adventure"] = "adventure-comic",
	["Anthology"] = "anthology-comic",
	["Anthropomorphic"] = "anthropomorphic-comic",
	["Biography"] = "biography-comic",
	["Children"] = "children-comic",
	["Comedy"] = "comedy-comic",
	["Crime"] = "crime-comic",
	["Drama"] = "drama-comic",
	["Family"] = "family-comic",
	["Fantasy"] = "fantasy-comic",
	["Fighting"] = "fighting-comic",
	["Graphic Novels"] = "graphic-novels-comic",
	["Historical"] = "historical-comic",
	["Horror"] = "horror-comic",
	["Leading Ladies"] = "leading-ladies-comic",
	["LGBTQ"] = "lgbtq-comic",
	["Literature"] = "literature-comic",
	["Manga"] = "manga-comic",
	["Martial Arts"] = "martial-arts-comic",
	["Military"] = "military-comic",
	["Mini-Series"] = "mini-series-comic",
	["Movies & TV"] = "movies-tv-comic",
	["Music"] = "music-comic",
	["Mystery"] = "mystery-comic",
	["Mythology"] = "mythology-comic",
	["Personal"] = "personal-comic",
	["Political"] = "political-comic",
	["Post-Apocalyptic"] = "post-apocalyptic-comic",
	["Psychological"] = "psychological-comic",
	["Pulp"] = "pulp-comic",
	["Religious"] = "religious-comic",
	["Robots"] = "robots-comic",
	["Romance"] = "romance-comic",
	["School Life"] = "school-life-comic",
	["Sci-Fi"] = "sci-fi-comic",
	["Slice of Life"] = "slice-of-life-comic",
	["Sport"] = "sport-comic",
	["Spy"] = "spy-comic",
	["Superhero"] = "superhero-comic",
	["Supernatural"] = "supernatural-comic",
	["Suspense"] = "suspense-comic",
	["Teen"] = "teen-comic",
	["Thriller"] = "thriller-comic",
	["Vampires"] = "vampires-comic",
	["Video Games"] = "video-games-comic",
	["War"] = "war-comic",
	["Western"] = "western-comic",
	["Zombies"] = "zombies-comic"
}

local function stringify(string)
	return string:gsub(
		"&#([^;]-);",
		function(a)
			local x = tonumber("0" .. a) or tonumber(a)
			return x and u8c(x) or "&#" .. a .. ";"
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

local function downloadCover(url)
	if not url then
		return nil
	end
	url = stringify(url)
	if url:sub(1, 2) == "//" then
		url = "https:" .. url
	elseif url:sub(1, 1) == "/" then
		url = XoXoComics2.Link .. url
	end
	return url:gsub("%%", "%%%%"):gsub(" ", "%%%%20")
end

local function addManga(dt, slug, name, cover)
	if slug and name and cover and #slug > 0 and #name > 0 then
		dt[#dt + 1] = CreateManga(name, slug, cover, XoXoComics2.ID, XoXoComics2.Link .. "/comic/" .. slug)
		dt.NoPages = false
		if #dt % 20 == 0 then
			coroutine.yield(false)
		end
	end
end

local function setNoPages(content, page, dt, added)
	local maxPage = 0
	for p in content:gmatch("[?&]page=(%d+)") do
		p = tonumber(p)
		if p and p > maxPage then
			maxPage = p
		end
	end
	if maxPage > 0 then
		dt.NoPages = added == 0 or page >= maxPage
	else
		dt.NoPages = true
	end
end

local function getGridManga(content, page, dt)
	dt.NoPages = true
	local before = #dt
	for Block in content:gmatch('<div class="item">%s*<figure class="clearfix">(.-)</figure>') do
		local slug = Block:match('href="[^"]*/comic/([^"/]+)"')
		local Name = Block:match("<h3>%s*<a[^>]*>(.-)</a>")
		local ImageLink = Block:match('data%-original="([^"]+)"') or Block:match('data%-src="([^"]+)"') or Block:match('<img[^>]-src="(https?[^"]+)"')
		addManga(dt, slug, Name and cleanName(Name), downloadCover(ImageLink))
	end
	setNoPages(content, page, dt, #dt - before)
end

local function getUpdateManga(content, page, dt)
	dt.NoPages = true
	local before = #dt
	for Link, Name, ImageLink in content:gmatch('<li class="row">.-<a href="([^"]+)" class="jtip"[^>]*>(.-)</a>.-data%-original="([^"]+)"') do
		local slug = Link:match("/comic/([^/]+)")
		addManga(dt, slug, Name and cleanName(Name), downloadCover(ImageLink))
	end
	setNoPages(content, page, dt, #dt - before)
end

function XoXoComics2:getPopularManga(page, dt)
	local link = self.Link .. "/hot-comic" .. (page > 1 and ("?page=" .. page) or "")
	getGridManga(downloadContent(link), page, dt)
end

function XoXoComics2:getLatestManga(page, dt)
	local link = self.Link .. "/comic-update" .. (page > 1 and ("?page=" .. page) or "")
	getUpdateManga(downloadContent(link), page, dt)
end

function XoXoComics2:searchManga(search, page, dt)
	local link = self.Link .. "/search-comic?keyword=" .. urlencode(search) .. (page > 1 and ("&page=" .. page) or "")
	getGridManga(downloadContent(link), page, dt)
end

function XoXoComics2:getTagManga(page, dt, tag)
	local slug = self.TagValues[tag]
	if not slug then
		dt.NoPages = true
		return
	end
	local link = self.Link .. "/" .. slug .. (page > 1 and ("?page=" .. page) or "")
	getGridManga(downloadContent(link), page, dt)
end

function XoXoComics2:getChapters(manga, dt)
	local content = downloadContent(self.Link .. "/comic/" .. manga.Link)
	local description = content:match("Summary</h3>%s*<p>(.-)</p>") or ""
	if description ~= "" then
		description = description:gsub("<br%s*/?>", "\n"):gsub("<.->", "")
		dt.Description = stringify(description):gsub("\n+", "\n"):gsub("^%s+", ""):gsub("%s+$", "")
	end
	local t = {}
	for Link, Name in content:gmatch('<div class="col%-xs%-9 chapter">%s*<a href="([^"]+)">%s*(.-)%s*</a>') do
		local RelativeLink = Link:match("^https?://[^/]+(/.*)$") or Link
		t[#t + 1] = {
			Name = cleanName(Name),
			Link = RelativeLink,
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

function XoXoComics2:prepareChapter(chapter, dt)
	local content = downloadContent(self.Link .. chapter.Link)
	local first = content:match('<div class="reading%-detail[^"]*">.-data%-original="([^"]+)"')
		or content:match('class="single%-page[^"]*"[^>]-data%-original="([^"]+)"')
	if not first then
		return
	end
	first = first:gsub("^//", "https://")
	local totalPages = tonumber(content:match("<b>%s*of%s*(%d+)%s*</b>") or "")
	if not totalPages then
		local select = content:match('<select id="selectPage">(.-)</select>') or ""
		totalPages = 0
		for _ in select:gmatch("<option") do
			totalPages = totalPages + 1
		end
	end
	if not totalPages or totalPages < 1 then
		totalPages = 1
	end
	local firstPath, query = first:match("^([^?]+)(.*)$")
	firstPath = firstPath or first
	local base, ext = firstPath:match("^(.*/)%d+%.([%w]+)$")
	if not base then
		totalPages = 1
	end
	for i = 1, totalPages do
		local url = base and (base .. i .. "." .. ext .. (query or "")) or first
		dt[#dt + 1] = url
		if i % 20 == 0 then
			coroutine.yield(false)
		end
	end
end

function XoXoComics2:loadChapterPage(link, dt)
	dt.Link = {
		Link = link,
		Header1 = "Sec-Fetch-Site: same-origin",
		Header2 = "Sec-Fetch-Dest: image",
		Header3 = "Sec-Fetch-Mode: no-cors",
		Header4 = "Accept: image/avif,image/webp,image/apng,image/svg+xml,image/*,*/*;q=0.8"
	}
end

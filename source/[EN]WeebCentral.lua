WeebCentral = Parser:new("WeebCentral", "https://weebcentral.com", "ENG", "WEEBCENTRALEN", 1)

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
			Header1 = "Referer: " .. WeebCentral.Link .. "/"
		}
	)
	while Threads.check(f) do
		coroutine.yield(false)
	end
	return f.text or ""
end

function WeebCentral:getSearchResults(link, dt)
	local content = downloadContent(link)
	dt.NoPages = true
	local added = 0
	for Link, ImageLink, Name in content:gmatch(
		'<a href="(https?://weebcentral%.com/series/[^"]+)"[^>]*>%s*<article.-<img src="([^"]+)" alt="([^"]+) cover"'
	) do
		local path = Link:match('(/series/[^"]+)$') or Link
		dt[#dt + 1] = CreateManga(
			stringify(Name),
			path,
			ImageLink:gsub("%%", "%%%%"),
			self.ID,
			path
		)
		added = added + 1
		if added % 15 == 0 then
			coroutine.yield(false)
		end
	end
	if added > 0 and content:match('hx%-get="[^"]*offset=%d+') then
		dt.NoPages = false
	end
end

function WeebCentral:getPopularManga(page, dt)
	self:getSearchResults(
		self.Link
			.. "/search/data?sort=Popularity&display_mode=Full%20Display&limit=32&offset="
			.. ((page - 1) * 32),
		dt
	)
end

function WeebCentral:getAZManga(page, dt)
	self:getSearchResults(
		self.Link
			.. "/search/data?sort=Alphabet&display_mode=Full%20Display&limit=32&offset="
			.. ((page - 1) * 32),
		dt
	)
end

function WeebCentral:searchManga(search, page, dt)
	self:getSearchResults(
		self.Link
			.. "/search/data?text="
			.. urlencode(search)
			.. "&sort=Best%20Match&display_mode=Full%20Display&limit=32&offset="
			.. ((page - 1) * 32),
		dt
	)
end

function WeebCentral:getLatestManga(page, dt)
	local content = downloadContent(self.Link .. "/latest-updates/" .. page)
	dt.NoPages = true
	local added = 0
	for Name, Body in content:gmatch('<article[^>]-data%-tip="([^"]-)"[^>]*>(.-)</article>') do
		local Link = Body:match('href="(/series/[^"]+)"')
		local ImageLink = Body:match('<img src="([^"]+)"')
		if Link and ImageLink then
			dt[#dt + 1] = CreateManga(
				stringify(Name),
				Link,
				ImageLink:gsub("%%", "%%%%"),
				self.ID,
				Link
			)
			added = added + 1
			if added % 15 == 0 then
				coroutine.yield(false)
			end
		end
	end
	if added > 0 and content:match('hx%-get="[^"]*latest%-updates/%d+') then
		dt.NoPages = false
	end
end

local function parseChapterList(content)
	local t = {}
	for Link, Html in content:gmatch('<a href="[^"]*/chapters/([^"]+)"[^>]*>(.-)</a>') do
		local Name = Html:match('(Chapter%s*[%d%.%-]+)')
		if not Name then
			Name = Html:gsub("<[^>]+>", ""):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
		end
		t[#t + 1] = {
			Name = stringify(Name),
			Link = Link,
			Pages = {}
		}
	end
	return t
end

function WeebCentral:getChapters(manga, dt)
	local seriesId = manga.Link:match("^/series/([^/]+)") or manga.Link
	local content = downloadContent(
		self.Link .. "/series/" .. seriesId .. "/chapter-select?current_chapter=00000000000000000000000000"
	)
	local t = parseChapterList(content)
	if #t == 0 then
		content = downloadContent(self.Link .. "/series/" .. seriesId .. "/full-chapter-list")
		t = parseChapterList(content)
	end
	if #t == 0 then
		content = downloadContent(self.Link .. manga.Link)
		t = parseChapterList(content)
	end
	for i = #t, 1, -1 do
		local chapter = t[i]
		chapter.Manga = manga
		dt[#dt + 1] = chapter
		if (#t - i + 1) % 50 == 0 then
			coroutine.yield(false)
		end
	end
end

function WeebCentral:prepareChapter(chapter, dt)
	local content = downloadContent(
		self.Link
			.. "/chapters/"
			.. chapter.Link
			.. "/images?is_prev=False&reading_style=long_strip&current_page=1"
	)
	for Link in content:gmatch('<img[^>]-src="([^"]+)"') do
		if Link:match("^https?://") and not Link:match("/static/") then
			dt[#dt + 1] = Link:gsub("%%", "%%%%")
			if #dt % 20 == 0 then
				coroutine.yield(false)
			end
		end
	end
end

function WeebCentral:loadChapterPage(link, dt)
	dt.Link = link
end

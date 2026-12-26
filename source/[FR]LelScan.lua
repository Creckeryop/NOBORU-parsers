LelScan = Parser:new("LelScan", "https://lelscan.net", "FRA", "LELSCANFRA", 1)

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

local function downloadContent(link)
	local f = {}
	Threads.insertTask(
		f,
		{
			Type = "StringRequest",
			Link = link,
			Table = f,
			Index = "text",
			Header1 = "Referer: " .. LelScan.Link .. "/"
		}
	)
	while Threads.check(f) do
		coroutine.yield(false)
	end
	return f.text or ""
end

local function getCatalogueItems(content)
	local items = {}
	for Slug, Query, Link, ImageLink, Name in content:gmatch(
		'<li class="cat%-item" data%-slug="([^"]+)" data%-q="([^"]*)"[^>]*>%s*<a class="cat%-link" href="([^"]+)"[^>]*>%s*<span class="cat%-cover">%s*<img src="([^"]+)"[^>]*>%s*</span>%s*<span class="cat%-body">%s*<span class="cat%-name">([^<]+)</span>'
	) do
		items[#items + 1] = {
			Slug = Slug,
			Query = Query,
			Link = Link,
			ImageLink = ImageLink,
			Name = Name
		}
	end
	return items
end

function LelScan:getCatalogue(page, dt, search)
	dt.NoPages = true
	if page > 1 then
		return
	end
	local content = downloadContent(self.Link .. "/")
	local items = getCatalogueItems(content)
	local query = search and search:lower() or ""
	local added = 0
	for _, item in ipairs(items) do
		if
			query == ""
			or item.Query:lower():find(query, 1, true)
			or item.Name:lower():find(query, 1, true)
		then
			local cover = item.ImageLink
			if cover:sub(1, 1) == "/" then
				cover = self.Link .. cover
			end
			dt[#dt + 1] = CreateManga(
				stringify(item.Name),
				item.Link,
				cover:gsub("%%", "%%%%"),
				self.ID,
				self.Link .. item.Link
			)
			added = added + 1
			if added % 15 == 0 then
				coroutine.yield(false)
			end
		end
	end
end

function LelScan:getPopularManga(page, dt)
	self:getCatalogue(page, dt)
end

function LelScan:getAZManga(page, dt)
	self:getCatalogue(page, dt)
end

function LelScan:searchManga(search, page, dt)
	self:getCatalogue(page, dt, search)
end

function LelScan:getLatestManga(page, dt)
	dt.NoPages = true
	if page > 1 then
		return
	end
	local content = downloadContent(self.Link .. "/")
	local seen = {}
	local added = 0
	for ChapterLink, ImageLink, Name in content:gmatch(
		'<li class="release[^"]*">%s*<a href="([^"]+)"[^>]*>%s*<span class="release%-cover">%s*<img src="([^"]+)"[^>]*>%s*</span>%s*<span class="release%-name">([^<]+)</span>'
	) do
		local slug = ChapterLink:match("^/([^/]+)/")
		if slug and not seen[slug] then
			seen[slug] = true
			local link = "/" .. slug .. "/"
			local cover = ImageLink
			if cover:sub(1, 1) == "/" then
				cover = self.Link .. cover
			end
			dt[#dt + 1] = CreateManga(
				stringify(Name),
				link,
				cover:gsub("%%", "%%%%"),
				self.ID,
				self.Link .. link
			)
			added = added + 1
			if added % 15 == 0 then
				coroutine.yield(false)
			end
		end
	end
end

function LelScan:getChapters(manga, dt)
	local content = downloadContent(self.Link .. manga.Link)
	local description = content:match('<p class="hero%-summary">(.-)</p>') or ""
	dt.Description = stringify(description:gsub("<[^>]+>", ""))
	local t = {}
	for Link, Name in content:gmatch(
		'<li class="chap[^"]*"[^>]*>%s*<a href="([^"]+)"[^>]*>%s*<span class="chap%-num">([^<]+)</span>'
	) do
		t[#t + 1] = {
			Name = stringify(Name),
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

function LelScan:prepareChapter(chapter, dt)
	local content = downloadContent(self.Link .. chapter.Link)
	local block = content:match('id="reader%-data"[^>]*>(.-)</script>')
	if not block then
		return
	end
	for Link in block:gmatch('"src":"([^"]+)"') do
		Link = Link:gsub("\\/", "/")
		if Link:sub(1, 1) == "/" then
			Link = self.Link .. Link
		end
		dt[#dt + 1] = Link:gsub("%%", "%%%%")
		if #dt % 20 == 0 then
			coroutine.yield(false)
		end
	end
end

function LelScan:loadChapterPage(link, dt)
	dt.Link = link
end

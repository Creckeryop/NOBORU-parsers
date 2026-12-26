Oremanga = Parser:new("Oremanga", "https://www.oremanga.net", "THA", "OREMANGATHA", 3)

---Requires decode_json/encode_json
Oremanga.Disabled = decode_json == nil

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

local function downloadContent(link)
	local file = {}
	Threads.insertTask(
		file,
		{
			Type = "StringRequest",
			Link = link,
			Table = file,
			Index = "string",
			Header1 = "Accept-Language: th-TH,th;q=0.9,en;q=0.8"
		}
	)
	while Threads.check(file) do
		coroutine.yield(false)
	end
	return file.string or ""
end

local function decode_url(u)
	u = u:gsub("&amp;", "&")
	local raw = u:match("[?&]url=([^&]+)")
	if raw then
		u = raw
	end
	u = u:gsub("%%(%x%x)", function(h)
		return string.char(tonumber(h, 16))
	end)
	if u:match("^//") then
		u = "https:" .. u
	elseif u:match("^/") then
		u = Oremanga.Link .. u
	end
	return u
end

local function chapter_num(number)
	local s = tostring(number or "")
	s = s:gsub("(%..-)0+$", "%1"):gsub("%.$", "")
	return s
end

function Oremanga:getManga(link, dt)
	local content = downloadContent(link)
	local t = dt
	t.NoPages = true
	for Link, ImageLink, Name in content:gmatch(
		'<a class="group flex[^"]*" href="/manga/([^"/]+)">.-<img[^>]-src="([^"]+)".-class="line%-clamp%-2[^"]*">([^<]+)<'
	) do
		local manga = CreateManga(
			stringify(Name:gsub("^%s+", ""):gsub("%s+$", "")),
			Link,
			decode_url(ImageLink):gsub("%%", "%%%%"),
			self.ID,
			self.Link .. "/manga/" .. Link
		)
		if manga then
			t.NoPages = false
			t[#t + 1] = manga
		end
		coroutine.yield(false)
	end
end

function Oremanga:getPopularManga(page, dt)
	local link = self.Link .. (page == 1 and "/popular" or ("/popular/page/" .. page))
	self:getManga(link, dt)
end

function Oremanga:getLatestManga(page, dt)
	local link = self.Link .. (page == 1 and "/latest" or ("/latest/page/" .. page))
	self:getManga(link, dt)
end

function Oremanga:getAZManga(page, dt)
	self:getPopularManga(page, dt)
end

function Oremanga:searchManga(search, page, dt)
	local content = downloadContent(self.Link .. "/api/v1/search?q=" .. search .. "&sort=relevance&page=" .. page)
	local ok, data = pcall(decode_json, content)
	dt.NoPages = true
	if not ok or type(data) ~= "table" or type(data.hits) ~= "table" then
		return
	end
	for _, hit in ipairs(data.hits) do
		local slug = hit.slug
		if slug then
			local name = hit.titleEn ~= "" and hit.titleEn or nil
			name = name or hit.titleTh or slug
			local cover = hit.cover or ""
			if cover:match("^/") then
				cover = self.Link .. cover
			end
			dt[#dt + 1] = CreateManga(
				stringify(name),
				slug,
				cover:gsub("%%", "%%%%"),
				self.ID,
				self.Link .. "/manga/" .. slug
			)
			dt.NoPages = false
		end
		coroutine.yield(false)
	end
end

function Oremanga:getChapters(manga, dt)
	local content = downloadContent(self.Link .. "/api/v1/series/" .. manga.Link .. "/chapter-list")
	local ok, data = pcall(decode_json, content)
	if not ok or type(data) ~= "table" or type(data.chapters) ~= "table" then
		return
	end
	local t = {}
	for _, ch in ipairs(data.chapters) do
		local num = chapter_num(ch.number)
		if num ~= "" then
			local name = "Chapter " .. num
			if ch.title and ch.title ~= "" then
				name = name .. " - " .. ch.title
			end
			t[#t + 1] = {
				Name = stringify(name),
				Link = "/manga/" .. manga.Link .. "/chapter-" .. num,
				Pages = {},
				Manga = manga
			}
		end
	end
	for i = #t, 1, -1 do
		dt[#dt + 1] = t[i]
	end
end

function Oremanga:prepareChapter(chapter, dt)
	local content = downloadContent(self.Link .. chapter.Link)
	local block = content:match('\\"pages\\":(%b[])')
	if not block then
		return
	end
	for Link in block:gmatch('\\"src\\":\\"([^\\"]+)\\"') do
		dt[#dt + 1] = Link:gsub("\\/", "/"):gsub("%%", "%%%%")
	end
end

function Oremanga:loadChapterPage(link, dt)
	dt.Link = link
end

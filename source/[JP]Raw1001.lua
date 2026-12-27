Raw1001 = Parser:new("Raw1001", "https://raw1001.net", "JAP", "RAW1001JP", 1)

-- Slug contract (raw1001):
-- Manga.Link = <series-slug> (no /manga/ prefix)
--   wanpisu002
--   puno-wu-qiha-gong-ji-li1no-zhenshikanai
--   er-du-zhuan-shengshita-shao-nianhasranku-mao-xian-zhetoshite-ping-wenni-guogosu-qian-shiga
-- Chapter.Link = <series-slug>/<chapter> (no /manga/ prefix)
--   wanpisu002/di1202hua
--   er-du-zhuan-shengshita-shao-nianhasranku-mao-xian-zhetoshite-ping-wenni-guogosu-qian-shiga/di57-3hua
-- Note: chapter pages load images from POST/GET /ajax/image/list/chap/<CHAPTER_ID>;
-- CHAPTER_ID is read from the chapter HTML and is not stored in Chapter.Link.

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
	local pager = content:match('<div class="blog%-pager[^"]*"[^>]*>(.-)</div>') or ""
	for p in pager:gmatch("/(%d+)/") do
		p = tonumber(p)
		if p and p > maxPage then
			maxPage = p
		end
	end
	for Name, Link, Cover in content:gmatch('<a title="([^"]*)" class="block pt%-140p" href="[^"]*/manga/([^"/]+)">%s*<img[^>]-data%-src="([^"]+)"') do
		if Cover:sub(1, 2) == "//" then
			Cover = "https:" .. Cover
		elseif Cover:sub(1, 1) == "/" then
			Cover = self.Link .. Cover
		end
		dt[#dt + 1] = CreateManga(
			cleanName(Name),
			Link,
			stringify(Cover):gsub("%%", "%%%%"):gsub(" ", "%%%%20"),
			self.ID,
			self.Link .. "/manga/" .. Link
		)
		added = added + 1
		if added % 20 == 0 then
			coroutine.yield(false)
		end
	end
	if maxPage > 0 then
		dt.NoPages = added == 0 or page >= maxPage
	else
		dt.NoPages = true
	end
end

function Raw1001:getLatestManga(page, dt)
	getMangaList(
		self,
		downloadContent(self.Link .. "/all-manga/" .. page .. "/?sort=last_update&status=0"),
		page,
		dt
	)
end

function Raw1001:getPopularManga(page, dt)
	getMangaList(
		self,
		downloadContent(self.Link .. "/all-manga/" .. page .. "/?sort=views&status=0"),
		page,
		dt
	)
end

function Raw1001:searchManga(search, page, dt)
	getMangaList(
		self,
		downloadContent(self.Link .. "/search/" .. page .. "/?keyword=" .. urlencode(search)),
		page,
		dt
	)
end

function Raw1001:getChapters(manga, dt)
	local content = downloadContent(self.Link .. "/manga/" .. manga.Link)
	local description = content:match('<div id="syn%-target">(.-)</div>') or ""
	if description ~= "" then
		description = cleanName(description)
		if description ~= "未詳" then
			dt.Description = description
		end
	end
	local t = {}
	for Link, Name in content:gmatch('<li[^>]*class="chapter"[^>]*>%s*<a href="([^"]+)"[^>]*>(.-)</a>') do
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

function Raw1001:prepareChapter(chapter, dt)
	local content = downloadContent(self.Link .. "/manga/" .. chapter.Link)
	local chapterId = content:match("const%s+CHAPTER_ID%s*=%s*(%d+)")
	if not chapterId or decode_json == nil then
		return
	end
	local jsonText = downloadContent(self.Link .. "/ajax/image/list/chap/" .. chapterId)
	local ok, data = pcall(decode_json, jsonText)
	if not ok or type(data) ~= "table" or type(data.html) ~= "string" then
		return
	end
	local pages = {}
	for attrs, block in data.html:gmatch('<div class="separator"([^>]*)>(.-)</div>') do
		local index = attrs:match('data%-index="(%d+)"')
		local link = block:match('<a href="([^"]+)" class="readImg"') or block:match('<a href="([^"]+)"')
		if index and link then
			pages[#pages + 1] = {
				index = tonumber(index),
				link = stringify(link)
			}
		end
	end
	table.sort(
		pages,
		function(a, b)
			return a.index < b.index
		end
	)
	local added = 0
	for i = 1, #pages do
		dt[#dt + 1] = pages[i].link:gsub("%%", "%%%%")
		added = added + 1
		if added % 20 == 0 then
			coroutine.yield(false)
		end
	end
end

function Raw1001:loadChapterPage(link, dt)
	dt.Link = link
end

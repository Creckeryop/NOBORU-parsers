ComX = Parser:new("Com-X.life", "https://com-x.life", "RUS", "COMXLIFE", 1)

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

local function json_unescape(str)
	str = str:gsub("\\u(%x%x%x%x)", function(h)
		return u8c(tonumber(h, 16))
	end)
	return str:gsub('\\"', '"'):gsub("\\/", "/"):gsub("\\\\", "\\")
end

local function downloadContent(link, postData)
	local f = {}
	local task = {
		Type = "StringRequest",
		Link = link,
		Table = f,
		Index = "text"
	}
	if postData then
		task.HttpMethod = POST_METHOD
		task.PostData = postData
		task.ContentType = XWWW
	end
	task.Header1 = "Referer: " .. ComX.Link .. "/"
	Threads.insertTask(f, task)
	while Threads.check(f) do
		coroutine.yield(false)
	end
	return f.text or ""
end

local function getMangaList(content, page, dt)
	dt.NoPages = true
	local maxPage = 0
	local added = 0
	for p in content:gmatch("page/(%d+)/") do
		p = tonumber(p)
		if p and p > maxPage then
			maxPage = p
		end
	end
	for Block in content:gmatch('<div class="readed d%-flex short">(.-)<div class="readed__progress">') do
		local fullLink = Block:match('href="([^"]+)"')
		local ImageLink = Block:match('<img[^>]-%sdata%-src="([^"]+)"') or Block:match('<img[^>]-%ssrc="([^"]+)"')
		local Name = Block:match('<h3 class="readed__title"><a[^>]*>(.-)</a>')
		if fullLink and ImageLink and Name and not ImageLink:find("^data:") then
			local Link = fullLink:match("^https?://[^/]+(/.*)$") or fullLink
			ImageLink = stringify(ImageLink)
			if ImageLink:sub(1, 2) == "//" then
				ImageLink = "https:" .. ImageLink
			elseif ImageLink:sub(1, 1) == "/" then
				ImageLink = ComX.Link .. ImageLink
			end
			dt[#dt + 1] = CreateManga(
				stringify(Name):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", ""),
				Link,
				ImageLink:gsub("%%", "%%%%"):gsub(" ", "%%%%20"),
				ComX.ID,
				ComX.Link .. Link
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

function ComX:getLatestManga(page, dt)
	local link = self.Link .. "/comix-read/" .. (page > 1 and ("page/" .. page .. "/") or "")
	getMangaList(downloadContent(link, "x=1"), page, dt)
end

function ComX:getPopularManga(page, dt)
	local link = self.Link .. "/comix-read/" .. (page > 1 and ("page/" .. page .. "/") or "")
	local content = downloadContent(
		link,
		"dlenewssortby=rating&dledirection=desc&set_new_sort=dle_sort_cat_1&set_direction_sort=dle_direction_cat_1"
	)
	getMangaList(content, page, dt)
end

function ComX:searchManga(search, page, dt)
	local link = self.Link .. "/search/" .. urlencode(search)
	if page > 1 then
		link = link .. "/page/" .. page .. "/"
	end
	getMangaList(downloadContent(link, "x=1"), page, dt)
end

function ComX:getChapters(manga, dt)
	local content = downloadContent(self.Link .. manga.Link, "x=1")
	local description = content:match('<div class="page__text full%-text clearfix">(.-)</div>') or ""
	if description ~= "" then
		description = description:gsub("<br%s*/?>", "\n"):gsub("<.->", "")
		description = stringify(description):gsub("\n+", "\n"):gsub("^%s+", ""):gsub("%s+$", "")
		dt.Description = description
	end
	local newsID = content:match('"news_id":(%d+)') or manga.Link:match("/(%d+)%-")
	if not newsID then
		return
	end
	local chapters = {}
	for id, posi, title in content:gmatch(
		'{"id":(%d+),"posi":(%d+),"pages":%d+,"title":"(.-)","volume":[^,]-,"number":[^,]-,"date":"[^"]*"}'
	) do
		chapters[#chapters + 1] = {
			id = id,
			posi = tonumber(posi) or 0,
			title = json_unescape(title)
		}
	end
	table.sort(
		chapters,
		function(a, b)
			return a.posi < b.posi
		end
	)
	for i = 1, #chapters do
		local chapter = chapters[i]
		local name = stringify(chapter.title):gsub("^%s+", ""):gsub("%s+$", "")
		if name == "" then
			name = "Chapter " .. tostring(chapter.posi)
		end
		dt[#dt + 1] = {
			Name = name,
			Link = "/reader/" .. newsID .. "/" .. chapter.id,
			Pages = {},
			Manga = manga
		}
		if i % 50 == 0 then
			coroutine.yield(false)
		end
	end
end

function ComX:prepareChapter(chapter, dt)
	local content = downloadContent(self.Link .. chapter.Link, "x=1")
	local images = content:match('"images":%[(.-)%]') or ""
	for Path in images:gmatch('"([^"]+)"') do
		dt[#dt + 1] = {
			Link = "https://img.com-x.life/comix/" .. Path:gsub("\\/", "/"):gsub("%%", "%%%%"),
			Header1 = "Referer: " .. self.Link .. "/"
		}
		if #dt % 20 == 0 then
			coroutine.yield(false)
		end
	end
end

function ComX:loadChapterPage(link, dt)
	dt.Link = link
end

DoujinHentai = Parser:new("DoujinHentai", "https://www.doujinhentai.net", "ESP", "DOUJINHENTAIESP", 4)

DoujinHentai.NSFW = true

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

function DoujinHentai:getManga(link, dt)
	local content = downloadContent(link)
	dt.NoPages = true
	for Link, ImageLink, Name in content:gmatch(
		'href="[^"]*/manga%-hentai/([^"/]+)"%s+class="block"[^>]*>.-<img[^>]-src=[\'"]([^\'"]+)[\'"][^>]-alt=[\'"]([^\'"]+)[\'"]'
	) do
		dt[#dt + 1] = CreateManga(
			stringify(Name:gsub("<[^>]->", "")),
			Link:gsub("%%", "%%%%"),
			ImageLink:gsub("%%", "%%%%"),
			self.ID,
			self.Link .. "/manga-hentai/" .. Link
		)
		dt.NoPages = false
		coroutine.yield(false)
	end
end

function DoujinHentai:getPopularManga(page, dt)
	self:getManga(self.Link .. "/lista-manga-hentai?orderby=views&page=" .. page, dt)
end

function DoujinHentai:getLatestManga(page, dt)
	self:getManga(self.Link .. "/lista-manga-hentai?orderby=last&page=" .. page, dt)
end

function DoujinHentai:getAZManga(page, dt)
	self:getManga(self.Link .. "/lista-manga-hentai?orderby=alphabet&page=" .. page, dt)
end

function DoujinHentai:searchManga(search, page, dt)
	local content = downloadContent(self.Link .. "/search?query=" .. search .. "&page=" .. page)
	dt.NoPages = true
	for Link, ImageLink, Name in content:gmatch(
		'href="[^"]*/manga%-hentai/([^"/]+)"%s+class="block"[^>]*>.-<img[^>]-src=[\'"]([^\'"]+)[\'"][^>]-alt=[\'"]([^\'"]+)[\'"]'
	) do
		dt[#dt + 1] = CreateManga(
			stringify(Name:gsub("<[^>]->", "")),
			Link:gsub("%%", "%%%%"),
			ImageLink:gsub("%%", "%%%%"),
			self.ID,
			self.Link .. "/manga-hentai/" .. Link
		)
		dt.NoPages = false
		coroutine.yield(false)
	end
end

function DoujinHentai:getChapters(manga, dt)
	local content = downloadContent(self.Link .. "/manga-hentai/" .. manga.Link)
	local t = {}
	for Link, Name, Sub in content:gmatch(
		'href="[^"]*/manga%-hentai/[^"/]+/([^"/]+)"%s+class="text%-lg font%-bold hover%-underline"[^>]*>%s*(.-)%s*</a>%s*<div[^>]*>%s*(.-)%s*</div>'
	) do
		local name = Sub:gsub("<[^>]->", ""):gsub("%s+$", ""):gsub("^%s+", "")
		if name == "" then
			name = Name:gsub("<[^>]->", "")
		end
		t[#t + 1] = {
			Name = stringify(name),
			Link = Link,
			Pages = {},
			Manga = manga
		}
	end
	if #t == 0 then
		for Link in content:gmatch('href="[^"]*/manga%-hentai/[^"/]+/([^"/]+)"') do
			t[#t + 1] = {
				Name = Link,
				Link = Link,
				Pages = {},
				Manga = manga
			}
			break
		end
	end
	if #t > 1 then
		local function num(c)
			return tonumber(c.Link:match("(%d+)%s*$")) or 0
		end
		local sorted = true
		for i = 2, #t do
			if num(t[i]) < num(t[i - 1]) then
				sorted = false
				break
			end
		end
		if not sorted then
			table.sort(t, function(a, b)
				return num(a) < num(b)
			end)
		end
	end
	for i = 1, #t do
		dt[#dt + 1] = t[i]
	end
end

function DoujinHentai:prepareChapter(chapter, dt)
	local content = downloadContent(
		self.Link .. "/manga-hentai/" .. chapter.Manga.Link .. "/" .. chapter.Link
	)
	local block = content:match("const pageUrls%s*=%s*(%b{})") or content:match("pageUrls%s*=%s*(%b{})")
	if not block then
		return
	end
	local pages = {}
	for k, v in block:gmatch('"(.-)"%s*:%s*"(.-)"') do
		pages[#pages + 1] = {
			n = tonumber(k) or 0,
			link = v:gsub("\\/", "/")
		}
	end
	table.sort(pages, function(a, b)
		return a.n < b.n
	end)
	for _, p in ipairs(pages) do
		dt[#dt + 1] = p.link:gsub("%%", "%%%%")
	end
end

function DoujinHentai:loadChapterPage(link, dt)
	dt.Link = link
end

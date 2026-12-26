nhentai = Parser:new("nhentai", "https://nhentai.to", "DIF", "NHENTAI", 5)

nhentai.NSFW = true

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
			Index = "text",
			Cookie = "age_ok=1",
			Header1 = "Accept-Language: en-US,en;q=0.9"
		}
	)
	while Threads.check(f) do
		coroutine.yield(false)
	end
	return f.text or ""
end

function nhentai:getManga(link, dt)
	local content = downloadContent(link)
	dt.NoPages = true
	for Block in content:gmatch('<div class="gallery"[^>]*>(.-)</a>%s*</div>') do
		local Link = Block:match('href="(/g/[^"]+)"')
		local ImageLink = Block:match('data%-src="([^"]+)"') or Block:match('src="([^"]+)"')
		local Name = Block:match('<div class="caption">(.-)</div>') or Block:match('alt="([^"]+)"')
		if Link and ImageLink and Name then
			dt[#dt + 1] = CreateManga(stringify(Name:gsub("<[^>]->", "")), Link, ImageLink, self.ID, self.Link .. Link)
			dt.NoPages = false
			coroutine.yield(false)
		end
	end
end

function nhentai:getPopularManga(page, dt)
	self:getManga(self.Link .. "/go?page=" .. page, dt)
end

function nhentai:searchManga(search, page, dt)
	self:getManga(self.Link .. "/search/?q=" .. search .. "&page=" .. page, dt)
end

function nhentai:getChapters(manga, dt)
	dt[#dt + 1] = {
		Name = "Read chapter",
		Link = manga.Link,
		Pages = {},
		Manga = manga
	}
end

function nhentai:prepareChapter(chapter, dt)
	local content = downloadContent(self.Link .. chapter.Link)
	for Tag in content:gmatch('<a[^>]-class="gallerythumb"[^>]->') do
		local Link = Tag:match('href="([^"]+)"')
		if Link then
			dt[#dt + 1] = self.Link .. Link
		end
	end
end

function nhentai:loadChapterPage(link, dt)
	local content = downloadContent(link)
	dt.Link = content:match('<img src="([^"]+)" class="fit%-horizontal"')
		or content:match('class="fit%-horizontal"[^>]-src="([^"]+)"')
		or content:match('id="image%-container".-<img src="([^"]+)"')
end

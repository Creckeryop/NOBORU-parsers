MangaHubRU = Parser:new("MangaHub (Русский)", "https://mangahub.ru", "RUS", "MANGAHUBRU", 2)

local function stringify(string)
	if u8c then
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
	else
		return string
	end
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
			Header1 = "Referer: " .. MangaHubRU.Link,
			Header2 = "Accept-Language: ru-RU,ru;q=0.9,en;q=0.8",
			Cookie = "confirm_age=1"
		}
	)
	while Threads.check(file) do
		coroutine.yield(false)
	end
	return file.string or ""
end

function MangaHubRU:getManga(link, dt)
	local content = downloadContent(link)
	dt.NoPages = true
	for Link, ImageLink, Name in content:gmatch(
		'<a href="/(title/[^"/]+)"[^>]*>.-<img[^>]-src="([^"]+)"[^>]-alt="([^"]*)"'
	) do
		if ImageLink:match("^https?://") == nil then
			ImageLink = self.Link .. ImageLink
		end
		dt[#dt + 1] = CreateManga(stringify(Name), Link, ImageLink:gsub("%%", "%%%%"), self.ID, self.Link .. "/" .. Link)
		dt.NoPages = false
		coroutine.yield(false)
	end
end

function MangaHubRU:getPopularManga(page, dt)
	self:getManga(self.Link .. "/explore?filter%5Bsort%5D=rating&filter%5Btypes%5D%5Bexcludes%5D=&filter%5Bgenres%5D%5Bexcludes%5D=&filter%5Bstatus%5D%5Bexcludes%5D=&filter%5Bcountry%5D%5Bexcludes%5D=&page=" .. page, dt)
end

function MangaHubRU:getLatestManga(page, dt)
	self:getManga(self.Link .. "/explore?filter%5Bsort%5D=update&filter%5Btypes%5D%5Bexcludes%5D=&filter%5Bgenres%5D%5Bexcludes%5D=&filter%5Bstatus%5D%5Bexcludes%5D=&filter%5Bcountry%5D%5Bexcludes%5D=&page=" .. page, dt)
end

function MangaHubRU:searchManga(search, page, dt)
	self:getManga(self.Link .. "/search?query=" .. search .. "&page=" .. page, dt)
end

function MangaHubRU:getChapters(manga, dt)
	local content = downloadContent(self.Link .. "/" .. manga.Link .. "/chapters") or ""
	local t = {}
	for Link, Name in content:gmatch(
		'href="/read/([^"]+)"[^>]*>%s*<span class="text%-truncate">%s*([^<]*)'
	) do
		t[#t + 1] = {
			Name = stringify(Name:gsub("[\t\n ]+", " ")),
			Link = Link,
			Pages = {},
			Manga = manga
		}
	end
	for i = #t, 1, -1 do
		dt[#dt + 1] = t[i]
	end
end

function MangaHubRU:prepareChapter(chapter, dt)
	local content = downloadContent(self.Link .. "/read/" .. chapter.Link)
	for Link in content:gmatch('reader%-viewer%-img[^>]-%ssrc="([^"]+)"') do
		if Link:match("^//") then
			Link = "https:" .. Link
		end
		dt[#dt + 1] = {
			Link = Link:gsub("%%", "%%%%"),
			Header1 = "Referer: " .. self.Link
		}
	end
end

function MangaHubRU:loadChapterPage(link, dt)
	dt.Link = link
end

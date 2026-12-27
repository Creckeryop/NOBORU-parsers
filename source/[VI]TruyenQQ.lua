if Settings.Version > 0.35 then
	TruyenQQ = Parser:new("TruyenQQ", "https://truyenqqko.com", "VIE", "TRUYENQQVIE", 6)

	-- Slug contract (truyenqqko):
	-- Manga.Link = <slug>-<id> (no leading slash or .html)
	--   one-piece-128
	--   van-co-toi-cuong-tong-11262
	--   onepunch-man-244
	--   ta-o-toa-tang-trang-thon-phe-linh-hon-tro-thanh-than-24102
	-- Chapter.Link = <manga-slug>-<id>-chap-<number>
	--   one-piece-128-chap-1016
	--   van-co-toi-cuong-tong-11262-chap-581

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
		local file = {}
		Threads.insertTask(
			file,
			{
				Type = "StringRequest",
				Link = link,
				Table = file,
				Index = "string",
				Cookie = "visit-read=1"
			}
		)
		while Threads.check(file) do
			coroutine.yield(false)
		end
		return file.string or ""
	end

	function TruyenQQ:getManga(link, dt)
		local content = downloadContent(link)
		local t = dt
		t.NoPages = true
		for ImageLink, Link, Name in content:gmatch('"book_avatar">.-src="([^"]-)".-book_info">.-<a.-href="[^"]-/truyen%-tranh/([^"]-)">([^>]-)</a>') do
			local manga = CreateManga(stringify(Name), Link, {Link = ImageLink, Header1 = "Referer: " .. link}, self.ID, self.Link .. "/truyen-tranh/" .. Link)
			if manga then
				t[#t + 1] = manga
				t.NoPages = false
			end
			coroutine.yield(false)
		end
	end

	function TruyenQQ:getPopularManga(page, dt)
		self:getManga(self.Link .. "/truyen-yeu-thich/trang-" .. page, dt)
	end

	function TruyenQQ:getLatestManga(page, dt)
		self:getManga(self.Link .. "/truyen-moi-cap-nhat/trang-" .. page, dt)
	end

	function TruyenQQ:searchManga(search, page, dt)
		local link = self.Link .. "/tim-kiem"
		if page > 1 then
			link = link .. "/trang-" .. page
		end
		self:getManga(link .. "?q=" .. urlencode(search), dt)
	end

	function TruyenQQ:getChapters(manga, dt)
		local content = downloadContent(self.Link .. "/truyen-tranh/" .. manga.Link)
		local description = (content:match('class="story%-detail%-info.-p>(.-)</p>') or ""):gsub("<br>", "\n"):gsub("<.->", ""):gsub("\n+", "\n"):gsub("^%s+", ""):gsub("%s+$", "")
		dt.Description = stringify(description)
		local t = {}
		for Link, Name in content:gmatch('chapter%-item">.-<a[^>]-href="[^"]-/truyen%-tranh/([^"]-)">([^>]-)</a>') do
			t[#t + 1] = {
				Name = stringify(Name):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", ""),
				Link = Link,
				Pages = {},
				Manga = manga
			}
		end
		for i = #t, 1, -1 do
			dt[#dt + 1] = t[i]
		end
	end

	function TruyenQQ:prepareChapter(chapter, dt)
		local content = downloadContent(self.Link .. "/truyen-tranh/" .. chapter.Link)
		local t = dt
		for Link in content:gmatch('<div id="page_%d+" class="page%-chapter">%s*<img[^>]-%ssrc="([^"]+)"') do
			t[#t + 1] = stringify(Link) .. "\n" .. self.Link .. "/truyen-tranh/" .. chapter.Link
		end
	end

	function TruyenQQ:loadChapterPage(link, dt)
		dt.Link = {
			Link = link:match("^(.-)\n") or "",
			Header1 = "Referer: " .. (link:match("\n(.-)$") or "")
		}
	end
end

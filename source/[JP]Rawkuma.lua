Rawkuma = Parser:new("Rawkuma", "https://rawkuma.net", "JAP", "RAWKUMAJP", 1)

-- Slug contract (rawkuma):
-- Manga.Link = <series-slug> (no /series/ prefix)
--   ore-no-shibou-flag-ga-todomaru-tokoro-o-shiranai
--   its-my-life
--   muteki-no-subaru
-- Chapter.Link = <series-slug>/chapter/<number>
--   ore-no-shibou-flag-ga-todomaru-tokoro-o-shiranai/chapter/1
--   futsu-no-keionbu/chapter/134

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

local function getApiList(self, link, page, dt)
	dt.NoPages = true
	local content = downloadContent(link)
	if decode_json == nil then
		return
	end
	local ok, data = pcall(decode_json, content)
	if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
		return
	end
	local added = 0
	for i = 1, #data.data do
		local item = data.data[i]
		if item.slug and item.title then
			local cover = item.coverUrl and stringify(item.coverUrl) or ""
			dt[#dt + 1] = CreateManga(
				cleanName(item.title),
				item.slug,
				cover:gsub("%%", "%%%%"):gsub(" ", "%%%%20"),
				self.ID,
				self.Link .. "/series/" .. item.slug
			)
			added = added + 1
			if added % 20 == 0 then
				coroutine.yield(false)
			end
		end
	end
	local totalPages = data.pagination and tonumber(data.pagination.totalPages) or 0
	if totalPages > 0 then
		dt.NoPages = added == 0 or page >= totalPages
	else
		dt.NoPages = true
	end
end

function Rawkuma:getLatestManga(page, dt)
	getApiList(
		self,
		self.Link .. "/api/v1/series?sort=updated&order=desc&page=" .. page .. "&limit=20",
		page,
		dt
	)
end

function Rawkuma:getPopularManga(page, dt)
	getApiList(
		self,
		self.Link .. "/api/v1/series?sort=views&order=desc&page=" .. page .. "&limit=20",
		page,
		dt
	)
end

function Rawkuma:searchManga(search, page, dt)
	getApiList(
		self,
		self.Link .. "/api/v1/series?q=" .. urlencode(search) .. "&sort=updated&order=desc&page=" .. page .. "&limit=20",
		page,
		dt
	)
end

function Rawkuma:getChapters(manga, dt)
	local content = downloadContent(self.Link .. "/series/" .. manga.Link)
	local description = content:match('<meta name="description" content="([^"]*)"') or ""
	if description ~= "" then
		dt.Description = cleanName(description)
	end
	local t = {}
	for Link, Name in content:gmatch('<a href="([^"]+/chapter/[^"]+)"[^>]*class="chapterMainLink">(.-)</a>') do
		local relative = Link:match("^/series/(.*)$") or Link:match("^https?://[^/]+/series/(.*)$")
		if relative then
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
	end
	for i = #t, 1, -1 do
		dt[#dt + 1] = t[i]
	end
end

function Rawkuma:prepareChapter(chapter, dt)
	local content = downloadContent(self.Link .. "/series/" .. chapter.Link)
	local added = 0
	for Link in content:gmatch('<img[^>]-class="[^"]*readerPage[^"]*"[^>]-%ssrc="(https://cdn%.rawkuma%.com/[^"]+)"') do
		dt[#dt + 1] = stringify(Link):gsub("%%", "%%%%")
		added = added + 1
		if added % 20 == 0 then
			coroutine.yield(false)
		end
	end
end

function Rawkuma:loadChapterPage(link, dt)
	dt.Link = link
end

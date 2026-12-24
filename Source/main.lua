require("corefunc")

if love_version_meets(10) then
	love.window.setDisplaySleepEnabled(true)
end

allowdebug = false
opt_disableversioncheck = false
opt_loadlevel = nil
opt_newlevel = false
opt_forcelanguagescreen = false

ved_ver_groups = {2,0}

ved_ver_string = ved_ver_groups[1] .. "." .. ved_ver_groups[2]

intermediate_version = false -- If true, this is a WIP version

if intermediate_version then
	-- Extra pair of brackets to not turn the number of bytes into the base for tonumber
	commitversion = anythingbutnil0((love.filesystem.read("commitversion")))
end

-- The plugin support version is based on the regular version number,
-- but as one integer, used in plugin_state.xml.
-- It does not necessarily have to increase with a new version of Ved.
-- (Ved 2.1 can use the same number as 2.0 if 2.1 is only a minor update that won't break any plugins.)
-- If this number is increased, it will auto-disable the plugin system for everyone
-- and people have to get new versions of their plugins.
-- 10000 represents a 1.x, 100 represents a x.1 (1000 is x.10),
-- and the last 00-99 can be used for pre-versions. But order them BEFORE the final version!
-- So 20400 represents 2.4, 20406 represents 2.5-pre06.
plugin_support_version = 20000

thismdeversion = 3

unsupportedplugins = 0

if love.setDeprecationOutput ~= nil then
	love.setDeprecationOutput(allowdebug or intermediate_version)
end

-- So that zooming in won't make tiles blurry, thanks TurtleP
if love.graphics.setDefaultFilter ~= nil then
	love.graphics.setDefaultFilter("linear", "nearest")
end

-- Avoiding chicken-and-egg problems here
function dodisplaysettings(reload)
	if reload then
		constraindisplaysettings(true)
	end

	local za,zb,zc = love.window.getMode()
	if s.psmallerscreen then
		za = 800
	else
		za = 896
	end
	zb = 480
	if love_version_meets(9,2) then
		local zd,ze,zf = love.window.getPosition()
		local zwidth,zheight = love.window.getDesktopDimensions(zf)
		zc.x = (zwidth-za*s.pscale)/2
		zc.y = (zheight-zb*s.pscale)/2
		if (love_version_meets(12)) then
			zc.displayindex = zf
		else
			zc.display = zf
		end
	end
	love.window.setMode(za*s.pscale,zb*s.pscale,zc)

	if s.psmallerscreen then
		screenoffset = 32
	else
		screenoffset = 128
	end

	if reload then
		package.loaded.scaling = false
		love.graphics.push()
		love.graphics.scale(s.pscale,s.pscale)

		-- Do this or tiles will be white, and that's not really right!
		-- (I am a rhyming legend)
		-- (If you're going to sing the above, "tiles will be white" and
		-- "that's not really right" should be 4 sixteenth notes and 1 eighth note)
		load_vvvvvv_tilesets()
		tile_batch_texture_needs_update = true

		-- Also do this or we'll have a blank map (no clever rhymes here)
		if level ~= nil then
			map_init()
		end
	else
		ved_require("scaling")
	end
end

begint = love.timer.getTime()
sincet = 0

print([[

@@  @@  @@@@@@  @@@@    The
@@  @@  @@      @@ @@       External
@@  @@  @@@@@@  @@  @@               VVVVVV
 @@@@   @@      @@ @@                       Level
  @@    @@@@@@  @@@@                              Editor
]])

print("Ved " .. ved_ver_human())
print("LÖVE " .. love_ver_human())
print(_VERSION)

print("")


if not love_version_meets(9,1) then
	require("incompatmain")
else
	utf8 = require("utf8lib_wrapper")
	require("coretext")

	-- How recent is our love2d version?
	if love_version_meets(10) then
		require("love10compat")

		if love_version_meets(11) then
			require("love11compat")

			if love_version_meets(12) then
				require("love12compat")
			end
		end
	end
	require("errorhandler")

	require("vedxml_defaults")

	require("plugins")
	loadplugins()

	-- Let's do some command line argument parsing!
	if #arg > 0 then
		local clargs = ved_require("clargs")

		local quit_ved = false

		for k,v in pairs(arg) do
			if k < 0 then
				-- Won't be looking at this one
			elseif v:sub(-7,-1) == ".vvvvvv" then
				opt_loadlevel = v
			elseif v:sub(1,2) == "--" then
				local a = v:sub(3,-1)
				if clargs[a] ~= nil and clargs[a].func ~= nil then
					local quit = clargs[a].func()
					if quit then
						quit_ved = true
					end
				end
			elseif v:sub(1,1) == "-" then
				for c = 2, v:len() do
					local a = clargs[v:sub(c,c)]
					if a ~= nil and clargs[a] ~= nil and clargs[a].func ~= nil then
						local quit = clargs[a].func()
						if quit then
							quit_ved = true
						end
					end
				end
			end
		end

		if quit_ved then
			love.event.quit()
			return
		end
	end

	if not love.filesystem.exists("crash_logs") then
		love.filesystem.createDirectory("crash_logs")
	end

	ime_textedited = ""
	ime_textstart = 0
	ime_textlength = 0

	ved_require("callback_load")
	ved_require("callback_draw")
	ved_require("callback_update")
	ved_require("callback_textinput")
	ved_require("callback_textedited")
	ved_require("callback_keypressed")
	ved_require("callback_keyreleased")
	ved_require("callback_mousepressed")
	ved_require("callback_mousereleased")
	ved_require("callback_wheelmoved")
	ved_require("callback_directorydropped")
	ved_require("callback_filedropped")
	ved_require("callback_focus")
	ved_require("callback_quit")
	ved_require("callback_threaderror")
end

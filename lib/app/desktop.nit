# This file is part of NIT ( http://www.nitlanguage.org ).
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Desktop app.nit support, shared by Linux and macOS
module desktop

import app

redef class App
	# Path to the asset folder of this program
	#
	# Relative path to the folder `assets` next to the executable, where
	# the compiler gathered the assets of the project and of its libraries at
	# build time.
	#
	# If the folder next to the executable is missing, fallback to `assets`
	# in the working directory. This should access the source asset folder
	# in the case the program runs in the interpreter from the root of the project.
	#
	# This value can be redefined to change the expected location.
	var assets_dir: String is lazy do
		var dir = sys.program_name.dirname
		var gathered = dir / "assets"
		if gathered.file_exists then return gathered
		return "assets"
	end

	redef fun setup
	do
		super

		on_create
		on_restore_state
		on_resume
	end

	redef fun run
	do
		super

		on_pause
		on_save_state
		on_stop
	end
end

redef class TextAsset
	redef fun load
	do
		var path = app.assets_dir / path
		var reader = path.to_path.open_ro
		var content = reader.read_all
		reader.close

		var error = reader.last_error
		if error != null then self.error = error

		self.to_s = content
		return content
	end
end

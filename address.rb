require 'nas/db/row'
require 'nas/util'

module NAS

class Address


    DB_TABLE = 'address'
    DB_SEQ = 'address_seq'
    DB_FIELDS = Array[ 'id','name', 'line1', 'line2', 'city', 'state', 'zip' ]
    DEFAULT_TIMEOUT = 1800
    include DB::Row

    def initialize( var )
	initialize_vars( var )
    end

    def Address.ParseLastLine( line )
	zip = state = city = ''
	zip_start = line=~/[\-0-9]{5,}/
	if zip_start
	    zip=line[/[\-0-9]{5,}/]
	    st = line[0...zip_start]
	    st_start = st=~/\w+\W+$/
	    if st_start
		state=st[st_start...st.size].strip
		state.gsub!(/\W/,'')
		city = st[0...st_start].strip
		city.gsub!(/\W/,'')
	    end
	end
	#puts city + ' : ' + state + ' : ' +  zip
	[ city, state, zip ]
    end
end


end # module NAS

#!/usr/bin/ruby -I/home/nas/code/allmedweb/lib -I/home/nas/code/allmedweb/ -C/home/nas/code/allmedweb

#require 'db'

#require 'test/unit'
#require 'test/db'
#require 'test/db_row'
#require 'test/inv_item'
#require 'test/inv_attribute'
#require 'test/inv_attribute_value'
#require 'test/inv_sku'
#require 'test/inv_category'


class WWWApp

end

module WWW

    class Foo < WWWApp
	
	class Barr < WWWApp

	end

    end
    class No_Show

    end

    class Ripper < WWWApp
	
	class Poo < WWWApp

	end
    end
end


def recur (mod)
    ms = mod + ".constants"
    members = eval( ms )
    h = Hash.new
    for m in members
#	puts mod + "::" + m
#	puts m == "WWWApp"

	if ( ! ( m == "WWWApp" ) ) &&  eval( mod + "::" + m + ".type.to_s" ) == "Class"
	    if eval( mod + "::" + m + ".ancestors.include? WWWApp" )
		puts mod + "::" + m
		a = Array.new
		a.push ( eval( mod + "::" + m + ".new" ) )
		a.push ( recur( mod+"::"+m ) )
		h[ m.downcase ] = a
	    end
	end
    end
    return h
end

#puts WWW::Foo::Barr::DB.ancestors
#h = recur( "WWW" )

#hnd = h['foo'] 
#puts hnd[1].keys
#puts WWW::Foo::Barr.constants



if ! [].empty? && false
    puts 'Empty'
else
    puts 'Not Empty'
end


__END__

uri = '/catalog.hms/edit/0/2?foo'

#f = uri.gsub!(/\?.*$/,'')

#md5 = Digest::MD5::new
#require "md5"

f = uri[/\d+$/].to_i

puts f


__END__







#

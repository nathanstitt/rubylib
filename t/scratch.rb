#!/usr/bin/ruby -I/home/nas/code/allmedweb/lib -I/home/nas/code/allmedweb/ -C/home/nas/code/allmedweb

# require 'www/handler/base'
# require 'www/handler/index'
# require 'www/handler/error'
# require 'www/handler/category'
# require 'www/handler/category/finder'
# require 'www/handler/item'
# require 'www/handler/item/slideshow'
# require 'www/handler/item/attributes'
# require 'www/handler/sku'
# require 'www/handler/item/attrspeedload'
# require 'www/request'
# require 'bdb'




s = "submit" #id.54.3445"

r = Regexp.new( /^id\.(\d+)\.(\d+)/ )
puts r.match( s ).to_a




__END__



	salt = ''
	2.times do
	    char = ''
	    char = (rand 255).chr until /[a-zA-Z0-9\.]/ =~ char
	    salt << char
	end

class String
    def to_b
	puts to_s[0]
	if to_s[0] == 116
	    true
	else
	    false
	end
    end
end

s = "sit"
regex = Regexp.new( /^192\.168\.0|^12\.10\.125/ )
puts  "12.10.125.6"  =~ regex

__END__


require 'eruby'

dbm = BD/var/www/bb_cookie.db",nil,0,0644)


cookie = "16fC6#wCBXeYlj9Oh5nEAAEA"
puts  dbm.get( cookie ).to_i


__END__

i = WWW::Handler::Item.new

class FCGI

    def env
	Hash['REQUEST_METHOD','GET']
    end

    def out
	$stdout
    end
end

#f = FCGI.new

#$r = WWW::Req.new( f )
#$handler=i
#i.edit( Array(3) )

begin
    i = INV::Item.new( 12 )



# puts '------------'
# puts i.skus.first.code
# for av in i.skus.first.attribute_values
#     puts av.attribute.db_pk.to_s + ' | ' + av.attribute.to_s + ' | ' + av.to_s
# end
avs = Array[
    INV::AttributeValue.new( 233),
    INV::AttributeValue.new( 235),
    INV::AttributeValue.new( 237),
    INV::AttributeValue.new( 236),
]

i.set_attribute_order( avs.first.attribute,1 );


 puts '------------'
     attrs = i.attributes_for_pass( 1,  avs )
     for attr in attrs
 	puts attr.to_s
     end
 puts '------------'

for ms in i.error_messages
    if ms.is_a? Array
	puts ms.first.to_s + " : " << ms[1].to_s
    else
	puts ms.to_s
    end
end

# puts '------------'
# avs=i.attributes_for_pass( 1,  avs ).first
# puts avs
# for av in i.attribute_values_for_attribute( avs,Array.new )
#     puts '     ' <<  av.to_s
# end
# puts '------------'
rescue Exception

    puts $!
    puts DB.instance.last_sql if $!.is_a? PGError
    puts $!.backtrace
end
#i.invalid_skus.each{|msg| puts msg }


__END__

User Msg: Database Query Failed  System Msg: select item.code,item.title,item.short_descrip,item.long_descrip from item where id = '3'
/home/nas/code/allmedweb/lib/db/row.rb:148:in `id_initialize'
/home/nas/code/allmedweb/lib/db/row.rb:83:in `initialize_vars'
/home/nas/code/allmedweb/lib/inv/item.rb:23:in `initialize'
/home/nas/code/allmedweb/lib/www/handler/item.rb:156:in `new'
/home/nas/code/allmedweb/lib/www/handler/item.rb:156:in `edit'
/home/nas/code/allmedweb/lib/www/handlers.rb:83:in `send'
/home/nas/code/allmedweb/lib/www/handlers.rb:83
/home/nas/code/allmedweb/lib/www/handlers.rb:49:in `each'
/home/nas/code/allmedweb/lib/www/handlers.rb:49

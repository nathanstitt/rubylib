require 'nas/www/cgi'
require 'tempfile'

module NAS

module WWW

class << CGI
    def remove_params
	if (const_defined?(:CGI_PARAMS))
	    remove_const(:CGI_PARAMS)
	    remove_const(:CGI_COOKIES)
	end
    end

end

class Req < CGI

    attr_accessor :html_header_sent, :html_footer_sent
    attr_reader :header_sent, :uri
    attr_writer :edit


    def initialize( r )
	@html_footer_sent=@html_header_sent=false
	CGI.remove_params
	@request = r
	super( r )
	@header_sent = false
	@uri = env_table['REQUEST_URI']
	@uri.gsub!(/\?.*$/,'')
    end
 
    def add_value( name, value )
	if @params.has_key?(name)
	    @params[name].push(value)
	else
	    @params[name] = [value]
	end
    end

    def set_key( key, value )
	self.set_params[key=>value]
    end

    def empty?
	keys.empty?
    end


    def ticket
	env_table['BB_COOKIE']
    end

    def last_req
	env_table['LAST_REQUEST'].to_i
    end

    def key_values( prefix )
	regex = Regexp.new( /^#{prefix}\./ )
	len = prefix.length
	for key in keys
	    if key =~ regex
		yield key[ len+1, key.length ], $r[key].first 
	    end
	end
    end

    def env_table
	@request.env
    end

    def stdinput
	@request.in
    end

    def stdoutput
	@request.out
    end

    def is_edit?
	@edit
    end

    def has_value?( key )
	if ! self[key] 
	    return false
	elsif self[key].empty?
	    return false
	elsif self[key].first.size == 0
	    return false
	end
	true
    end

    def value( name )
	self[name].first
    end
  
    def fetch( name, sec=nil )
	if has_value?( name )
	    value(name)
	else
	    sec
	end
    end

    def save_to_obj(obj)
	obj.fields do | method |
	    if self.has_key? method
		val = self[ method ].first
		val = self[ method ].first.read if val.is_a? StringIO
		obj.send( method + '=',  val ) if obj.send( method ).to_s != val
	    end
	end
    end

    def to_h
	ret=Hash.new
	@params.keys.each do | key |
	    ret[key] = self.value( key )
	end
	ret
    end

    def three_prong( obj, key )
	v = self.value( key )
	if ! v
	    v = obj.method( key ).call
	end
	v='' if ! v
	return v
    end

    def std_header
	if @header_sent 
	    raise 'Header already sent'
        end
	print "Content-Type: text/html\r\n\r\n" if  ! @header_sent 
	@header_sent = true
        NAS::LocalConfig::HTTP_OK
    end

    def txt_header
	if @header_sent 
	    raise 'Header already sent'
        end
	print "Content-Type: text/plain\r\n\r\n" if  ! @header_sent 
	@header_sent = true
        NAS::LocalConfig::HTTP_OK
    end

    def redirect( loc )
	if @header_sent 
	    raise 'Header already sent'
        end
        print "Status: 302 Temporarily Moved \nLocation: " + loc + "\r\n\r\n";
        NAS::LocalConfig::HTTP_OK
    end

    def send_header( line )
	print line if  ! @header_sent 
	@header_sent = true
    end

    def send_headers( lines )
	if  ! @header_sent 
	    for l in lines
		print l
	    end
	    @header_sent = true
	end
    end
end


end # module WWW

end # module NAS

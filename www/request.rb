require 'www/cgi'

class << CGI
    def remove_params
	if (const_defined?(:CGI_PARAMS))
	    remove_const(:CGI_PARAMS)
	    remove_const(:CGI_COOKIES)
	end
    end
end

module WWW



class Req < CGI

    def initialize( r )
	CGI.remove_params
	@request = r
	super
	@header_sent = false
	@uri = env_table['REQUEST_URI']
	@uri.gsub!(/\?.*$/,'')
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

    def test

    end

    def uri
	@uri
    end

    def std_header
	if  ! @header_sent 
	    print "Content-Type: text/html\r\n"
	    print "\r\n"
	    @header_sent = true
	end
    end
end


end # module WWW

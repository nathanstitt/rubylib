raise "Please, use ruby1.5.4 or later." if RUBY_VERSION < "1.5.4"
require 'English'

module NAS

module WWW

class CGI
    CR  = "\015"
    LF  = "\012"
    EOL = CR + LF
    REVISION = '$Id$'
    NEEDS_BINMODE = true if /WIN/ni.match(RUBY_PLATFORM)
    PATH_SEPARATOR = {'UNIX'=>'/', 'WINDOWS'=>'\\', 'MACINTOSH'=>':'}
    HTTP_STATUS = {
	"OK"                  => "200 OK",
	"PARTIAL_CONTENT"     => "206 Partial Content",
	"MULTIPLE_CHOICES"    => "300 Multiple Choices",
	"MOVED"               => "301 Moved Permanently",
	"REDIRECT"            => "302 Found",
	"NOT_MODIFIED"        => "304 Not Modified",
	"BAD_REQUEST"         => "400 Bad Request",
	"AUTH_REQUIRED"       => "401 Authorization Required",
	"FORBIDDEN"           => "403 Forbidden",
	"NOT_FOUND"           => "404 Not Found",
	"METHOD_NOT_ALLOWED"  => "405 Method Not Allowed",
	"NOT_ACCEPTABLE"      => "406 Not Acceptable",
	"LENGTH_REQUIRED"     => "411 Length Required",
	"PRECONDITION_FAILED" => "412 Rrecondition Failed",
	"SERVER_ERROR"        => "500 Internal Server Error",
	"NOT_IMPLEMENTED"     => "501 Method Not Implemented",
	"BAD_GATEWAY"         => "502 Bad Gateway",
	"VARIANT_ALSO_VARIES" => "506 Variant Also Negotiates"
    }
    RFC822_DAYS = %w[ Sun Mon Tue Wed Thu Fri Sat ]
    RFC822_MONTHS = %w[ Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec ]
    def env_table
	ENV
    end
    def stdinput
	$stdin
    end
    def stdoutput
	$DEFAULT_OUTPUT
    end
    private :env_table, :stdinput, :stdoutput

    def CGI::escape(string)
	string.gsub(/([^ a-zA-Z0-9_.-]+)/n) do
	    '%' + $1.unpack('H2' * $1.size).join('%').upcase
	end.tr(' ', '+')
    end

    def CGI::unescape(string)
	string.tr('+', ' ').gsub(/((?:%[0-9a-fA-F]{2})+)/n) do
	    [$1.delete('%')].pack('H*')
	end
    end
    
    module RTF
	def RTF::escape(string)
	    string.gsub("'",'&#39;').gsub("\n",'').gsub("\r",' ' )
	end

	def RTF::edit_box( title, name, default,x=500,y=200 )
	    <<-EOS
	    <noscript><p><b>Javascript must be enabled to use rich text editing.</b></p></noscript>
            <script language="JavaScript" type="text/javascript">
            <!--
               writeRichText('#{title}', '#{name}', '#{RTF::escape(default.to_s)}', #{x},#{y}, true, false);
            //-->
            </script>
            EOS
        end

        def RTF::init
	    <<-EOS
            <script language="JavaScript" type="text/javascript" src="/js/richtext.js"></script>
            <script language="JavaScript" type="text/javascript">
            <!--
            function submitRTForm() {
                 updateRTEs();
	         return true;
            }
            initRTE("/img/rte/", "/css/", "");
            //-->
            </script>
            EOS
	end
    end

    def CGI::escapeHTML(string)
	string.gsub(/&/n, '&amp;').gsub(/\"/n, '&quot;').gsub(/>/n, '&gt;').gsub(/</n, '&lt;')
    end

    def CGI::unescapeHTML(string)
	string.gsub(/&(.*?);/n) do
	    match = $1.dup
	    case match
	    when /\Aamp\z/ni           then '&'
	    when /\Aquot\z/ni          then '"'
	    when /\Agt\z/ni            then '>'
	    when /\Alt\z/ni            then '<'
	    when /\A#0*(\d+)\z/n       then
		if Integer($1) < 256
		    Integer($1).chr
		else
		    if Integer($1) < 65536 and ($KCODE[0] == ?u or $KCODE[0] == ?U)
			[Integer($1)].pack("U")
		    else
			"&##{$1};"
		    end
		end
	    when /\A#x([0-9a-f]+)\z/ni then
		if $1.hex < 256
		    $1.hex.chr
		else
		    if $1.hex < 65536 and ($KCODE[0] == ?u or $KCODE[0] == ?U)
			[$1.hex].pack("U")
		    else
			"&#x#{$1};"
		    end
		end
	    else
		"&#{match};"
	    end
	end
    end

    def CGI::escapeElement(string, *elements)
	elements = elements[0] if elements[0].kind_of?(Array)
	unless elements.empty?
	    string.gsub(/<\/?(?:#{elements.join("|")})(?!\w)(?:.|\n)*?>/ni) do
		CGI::escapeHTML($&)
	    end
	else
	    string
	end
    end

    def CGI::unescapeElement(string, *elements)
	elements = elements[0] if elements[0].kind_of?(Array)
	unless elements.empty?
	    string.gsub(/&lt;\/?(?:#{elements.join("|")})(?!\w)(?:.|\n)*?&gt;/ni) do
		CGI::unescapeHTML($&)
	    end
	else
	    string
	end
    end

    def CGI::rfc1123_date(time)
	t = time.clone.gmtime
	return format("%s, %.2d %s %.4d %.2d:%.2d:%.2d GMT",
		      RFC822_DAYS[t.wday], t.day, RFC822_MONTHS[t.month-1], t.year,
		      t.hour, t.min, t.sec)
    end

    def header(options = "text/html")
	buf = ""
	case options
	when String
	    options = { "type" => options }
	when Hash
	    options = options.dup
	end
	unless options.has_key?("type")
	    options["type"] = "text/html"
	end
	if options.has_key?("charset")
	    options["type"] += "; charset=" + options.delete("charset")
	end
	options.delete("nph") if defined?(MOD_RUBY)
	if options.delete("nph") or /IIS/n.match(env_table['SERVER_SOFTWARE'])
	    buf += (env_table["SERVER_PROTOCOL"] or "HTTP/1.0")  + " " +
		(HTTP_STATUS[options["status"]] or options["status"] or "200 OK") +
		EOL +
		"Date: " + CGI::rfc1123_date(Time.now) + EOL
	    unless options.has_key?("server")
		options["server"] = (env_table['SERVER_SOFTWARE'] or "")
	    end
	    unless options.has_key?("connection")
		options["connection"] = "close"
	    end
	    options.delete("status")
	end
	if options.has_key?("status")
	    buf += "Status: " +
		(HTTP_STATUS[options["status"]] or options["status"]) + EOL
	    options.delete("status")
	end
	if options.has_key?("server")
	    buf += "Server: " + options.delete("server") + EOL
	end
	if options.has_key?("connection")
	    buf += "Connection: " + options.delete("connection") + EOL
	end
	buf += "Content-Type: " + options.delete("type") + EOL
	if options.has_key?("length")
	    buf += "Content-Length: " + options.delete("length").to_s + EOL
	end
	if options.has_key?("language")
	    buf += "Content-Language: " + options.delete("language") + EOL
	end
	if options.has_key?("expires")
	    buf += "Expires: " + CGI::rfc1123_date( options.delete("expires") ) + EOL
	end
	if options.has_key?("cookie")
	    if options["cookie"].kind_of?(String) or
		    options["cookie"].kind_of?(Cookie)
		buf += "Set-Cookie: " + options.delete("cookie").to_s + EOL
	    elsif options["cookie"].kind_of?(Array)
		options.delete("cookie").each{|cookie|
		    buf += "Set-Cookie: " + cookie.to_s + EOL
		}
	    elsif options["cookie"].kind_of?(Hash)
		options.delete("cookie").each_value{|cookie|
		    buf += "Set-Cookie: " + cookie.to_s + EOL
		}
	    end
	end
	if @output_cookies
	    for cookie in @output_cookies
		buf += "Set-Cookie: " + cookie.to_s + EOL
	    end
	end
	options.each{|key, value|
	    buf += key + ": " + value.to_s + EOL
	}
	if defined?(MOD_RUBY)
	    table = Apache::request.headers_out
	    buf.scan(/([^:]+): (.+)#{EOL}/n){ |name, value|
		$stderr.printf("name:%s value:%s\n", name, value) if $DEBUG
		case name
		when 'Set-Cookie'
		    table.add($1, $2)
		when /^status$/ni
		    Apache::request.status_line = value
		    Apache::request.status = value.to_i
		when /^content-type$/ni
		    Apache::request.content_type = value
		when /^content-encoding$/ni
		    Apache::request.content_encoding = value
		when /^location$/ni
		    if Apache::request.status == 200
			Apache::request.status = 302
		    end
		    Apache::request.headers_out[name] = value
		else
		    Apache::request.headers_out[name] = value
		end
	    }
	    Apache::request.send_http_header
	    ''
	else
	    buf + EOL
	end
    end # header()

    def out(options = "text/html")
	options = { "type" => options } if options.kind_of?(String)
	content = yield
	if options.has_key?("charset")
	    require "nkf"
	    case options["charset"]
	    when /iso-2022-jp/ni
		content = NKF::nkf('-j', content)
		options["language"] = "ja" unless options.has_key?("language")
	    when /euc-jp/ni
		content = NKF::nkf('-e', content)
		options["language"] = "ja" unless options.has_key?("language")
	    when /shift_jis/ni
		content = NKF::nkf('-s', content)
		options["language"] = "ja" unless options.has_key?("language")
	    end
	end
	options["length"] = content.length.to_s
	output = stdoutput
	output.binmode if defined? output.binmode
	output.print header(options)
	output.print content unless "HEAD" == env_table['REQUEST_METHOD']
    end





    def print(*options)
	stdoutput.print(*options)
    end


    require "delegate"
    class Cookie < SimpleDelegator
	def initialize(name = "", *value)
	    options = if name.kind_of?(String)
			  { "name" => name, "value" => value }
		      else
			  name
		      end
	    unless options.has_key?("name")
		raise ArgumentError, "`name' required"
	    end
	    @name = options["name"]
	    @value = Array(options["value"])
	    # simple support for IE
	    if options["path"]
		@path = options["path"]
	    else
		%r|^(.*/)|.match(ENV["SCRIPT_NAME"])
		@path = ($1 or "")
	    end
	    @domain = options["domain"]
	    @expires = options["expires"]
	    @secure = options["secure"] == true ? true : false
	    super(@value)
	end
	attr_accessor("name", "value", "path", "domain", "expires")
	attr_reader("secure")
	def secure=(val)
	    @secure = val if val == true or val == false
	    @secure
	end
	def to_s
	    buf = ""
	    buf += @name + '='
	    if @value.kind_of?(String)
		buf += CGI::escape(@value)
	    else
		buf += @value.collect{|v| CGI::escape(v) }.join("&")
	    end
	    if @domain
		buf += '; domain=' + @domain
	    end
	    if @path
		buf += '; path=' + @path
	    end
	    if @expires
		buf += '; expires=' + CGI::rfc1123_date(@expires)
	    end
	    if @secure == true
		buf += '; secure'
	    end
	    buf
	end
    end # class Cookie

    def Cookie::parse(raw_cookie)
	cookies = Hash.new([])
	return cookies unless raw_cookie
	raw_cookie.split('; ').each do |pairs|
	    name, values = pairs.split('=',2)
	    name = CGI::unescape(name)
	    values ||= ""
	    values = values.split('&').collect{|v| CGI::unescape(v) }
	    unless cookies.has_key?(name)
		cookies[name] = Cookie::new({ "name" => name, "value" => values })
	    end
	end
	cookies
    end

    def CGI::parse(query)
	params = Hash.new([])
	query.split(/[&;]/n).each do |pairs|
	    key, value = pairs.split('=',2).collect{|v| CGI::unescape(v) }
	    if params.has_key?(key)
		params[key].push(value)
	    else
		params[key] = [value]
	    end
	end
	params
    end
    module QueryExtension
	for env in %w[ CONTENT_LENGTH SERVER_PORT ]
	    eval( <<-END )
	    def #{env.sub(/^HTTP_/n, '').downcase}
	    env_table["#{env}"] && Integer(env_table["#{env}"])
	end
	END
    end
    for env in %w[ AUTH_TYPE CONTENT_TYPE GATEWAY_INTERFACE PATH_INFO
	    PATH_TRANSLATED QUERY_STRING REMOTE_ADDR REMOTE_HOST
	    REMOTE_IDENT REMOTE_USER REQUEST_METHOD SCRIPT_NAME
	    SERVER_NAME SERVER_PROTOCOL SERVER_SOFTWARE
	    HTTP_ACCEPT HTTP_ACCEPT_CHARSET HTTP_ACCEPT_ENCODING
	    HTTP_ACCEPT_LANGUAGE HTTP_CACHE_CONTROL HTTP_FROM HTTP_HOST
	    HTTP_NEGOTIATE HTTP_PRAGMA HTTP_REFERER HTTP_USER_AGENT ]
	eval( <<-END )
	def #{env.sub(/^HTTP_/n, '').downcase}
	env_table["#{env}"]
    end
    END
end
def raw_cookie
    env_table["HTTP_COOKIE"]
end
def raw_cookie2
    env_table["HTTP_COOKIE2"]
end
attr_accessor("cookies")
attr("params")
def params=(hash)
    @params.clear
    @params.update(hash)
end
def read_multipart(boundary, content_length)
    params = Hash.new([])
    boundary = "--" + boundary
    buf = ""
    bufsize = 10 * 1024
    # start multipart/form-data
    stdinput.binmode
    boundary_size = boundary.size + EOL.size
    content_length -= boundary_size
    status = stdinput.read(boundary_size)
    if nil == status
	raise EOFError, "no content body"
    elsif boundary + EOL != status
	raise EOFError, "bad content body"
    end
    until -1 == content_length
	head = nil
	if 10240 < content_length
	    require "tempfile"
	    body = Tempfile.new("CGI")
	else
	    begin
		require "stringio" if not defined? StringIO
		body = StringIO.new
	    rescue LoadError
		require "tempfile"
		body = Tempfile.new("CGI")
	    end
	end
	body.binmode
	until head and /#{boundary}(?:#{EOL}|--)/n.match(buf)
	    if (not head) and /#{EOL}#{EOL}/n.match(buf)
		buf = buf.sub(/\A((?:.|\n)*?#{EOL})#{EOL}/n) do
		    head = $1.dup
		    ""
		end
		next
	    end
	    if head and ( (EOL + boundary + EOL).size < buf.size )
		body.print buf[0 ... (buf.size - (EOL + boundary + EOL).size)]
		buf[0 ... (buf.size - (EOL + boundary + EOL).size)] = ""
	    end
	    c = if bufsize < content_length
		    stdinput.read(bufsize) or ''
		else
		    stdinput.read(content_length) or ''
		end
	    buf += c
	    content_length -= c.size
	end
	buf = buf.sub(/\A((?:.|\n)*?)(?:#{EOL})?#{boundary}(#{EOL}|--)/n) do
	    body.print $1
	    if "--" == $2
		content_length = -1
	    end
	    ""
	end
	body.rewind
	eval <<-END
	def body.local_path
	    String.new
	    #body.path.dump
	end
	END
	/Content-Disposition:.* filename="?([^\";]*)"?/ni.match(head)
	eval <<-END
	def body.original_filename
	    #{
	    filename = ($1 or "").dup
	    if /Mac/ni.match(env_table['HTTP_USER_AGENT']) and
		    /Mozilla/ni.match(env_table['HTTP_USER_AGENT']) and
		    (not /MSIE/ni.match(env_table['HTTP_USER_AGENT']))
		CGI::unescape(filename)
	    else
		filename
	    end.dump.untaint
	}.taint
    end
    END
    /Content-Type: (.*)/ni.match(head)
    eval <<-END
    def body.content_type
	#{($1 or "").dump.untaint}.taint
    end
    END
    /Content-Disposition:.* name="?([^\";]*)"?/ni.match(head)
    name = $1.dup
    if params.has_key?(name)
	params[name].push(body)
    else
	params[name] = [body]
    end
end
params
   end # read_multipart
   private :read_multipart

   # offline mode. read name=value pairs on standard input.
   def read_from_cmdline
       require "shellwords"
       string = unless ARGV.empty?
		    ARGV.join(' ')
		else
		    if STDIN.tty?
			STDERR.print(
				     %|(offline mode: enter name=value pairs on standard input)\n|
				     )
		    end
		    readlines.join(' ').gsub(/\n/n, '')
		end.gsub(/\\=/n, '%3D').gsub(/\\&/n, '%26')
       words = Shellwords.shellwords(string)
       if words.find{|x| /=/n.match(x) }
	   words.join('&')
       else
	   words.join('+')
       end
   end
   private :read_from_cmdline
   def initialize_query()
       if ("POST" == env_table['REQUEST_METHOD']) and
	       %r|\Amultipart/form-data.*boundary=\"?([^\";,]+)\"?|n.match(env_table['CONTENT_TYPE'])
	   boundary = $1.dup
	   @params = read_multipart(boundary, Integer(env_table['CONTENT_LENGTH']))
       else
	   @params = CGI::parse(
				case env_table['REQUEST_METHOD']
				when "GET", "HEAD"
				    if defined?(MOD_RUBY)
					Apache::request.args or ""
				    else
					env_table['QUERY_STRING'] or ""
				    end
				when "POST"
				    stdinput.binmode
				    stdinput.read(Integer(env_table['CONTENT_LENGTH'])) or ''
				else
				    read_from_cmdline
				end
				)
       end
       @cookies = CGI::Cookie::parse((env_table['HTTP_COOKIE'] or env_table['COOKIE']))
   end
   #   private :initialize_query
   def [](*args)
       @params[*args]
   end
   def keys(*args)
       @params.keys(*args)
   end
   def has_key?(*args)
       @params.has_key?(*args)
   end
   alias key? has_key?
   alias include? has_key?
  end # QueryExtension

  def initialize(type = "query")
    if defined?(MOD_RUBY) && !ENV.key?("GATEWAY_INTERFACE")
      Apache.request.setup_cgi_env
    end
    extend QueryExtension
    if "POST" != env_table['REQUEST_METHOD']
      initialize_query()  # set @params, @cookies
    else
      if defined?(CGI_PARAMS)
        @params  = CGI_PARAMS.nil?  ? nil : CGI_PARAMS.dup
        @cookies = CGI_COOKIES.nil? ? nil : CGI_COOKIES.dup
      else
        initialize_query()  # set @params, @cookies
        eval "CGI_PARAMS  = @params.nil?  ? nil : @params.dup"
        eval "CGI_COOKIES = @cookies.nil? ? nil : @cookies.dup"
        if defined?(MOD_RUBY) and (RUBY_VERSION < "1.4.3")
          raise "Please, use ruby1.4.3 or later."
        else
          at_exit() do
            if defined?(CGI_PARAMS)
          #    self.class.class_eval("remove_const(:CGI_PARAMS)")
          #    self.class.class_eval("remove_const(:CGI_COOKIES)")
            end
          end
        end
      end
    end
    @output_cookies = nil
    @output_hidden = nil

  end


end

end

end # module NAS


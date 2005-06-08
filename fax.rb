
require 'singleton'
require 'nas/jabber4r/jabber4r'
require 'nas/fax/cover_sheet'

module NAS

class Fax

    ELEMENTS = Array[ 
	Array[ 'instructions',"Greetings User!\nI will now ask you a series of questions regarding your fax request.\n\nIf this window is closed or a question is answered incorrectly, I will ask it again.  If decide you do not want to send a fax type quit and your request will be forgotten.\nType ok to begin." ],
	Array[ 'fax_number','Fax Number:' ],
	Array[ 'invalid_number',"That fax number is not valid.\nFax numbers should be of the form XXX-XXXX or XXX-XXX-XXXX (you may leave out the dashes of you wish)\nFax Number:" ],
	Array[ 'cover_sheet','Send Cover Sheet with Fax? (Y/N)'],
	Array[ 'from_name', 'Your Name/Title:' ],
	Array[ 'to_name', 'Person to send to:' ],
	Array[ 'to_company', 'Company to send to:'],
	Array[ 'comments', 'Comments to add to coversheet:' ],
	Array[ 'confirm', '' ],
    ]

    
    attr_reader :from_user, :file_name, :page_count, :fax_number
    attr_accessor :failure, :cover_sheet, :to_name, :to_company, :comments, :last_answer_time, :confirm, :instructions, :from_name, :pid

    def initialize( user,file )
	@failure=false
	@from_user = user
	@file_name = file
	@last_answer_time=Time.at(0)
    end
    def fax_number=(num)
	num.gsub!(/^1/,'')
	num.gsub!(/\D/,'')
	@fax_number=num
    end
    def reset
	@failure=@cover_sheet=@confirm=@fax_number=@from_name=@to_name=@to_company=@comments=nil
    end


    def to_s
	if @cover_sheet
	    <<-EOT
	      From: #{@from_name}
		To: #{@to_name} #{@to_company}
	    Number: #{@fax_number}
	  Comments: #{@comments}
          EOT
	else
	    <<-EOT
	    Fax To: #{@fax_number}
	    EOT
	end
    end


    def Fax.send( user, file )
	fax=Fax.new(user,file)
	session = Jabber::Session.bind("fax@talk.allmed.net/#{$$}", 'nejiwj9')

	mt = Thread.new do
	    begin
		while true
		    if Time.now-fax.last_answer_time && ! fax.complete?
			session.new_message("#{user}@talk.allmed.net").set_body( fax.next_question ).send
		    end
		    sleep 15
		end
	    rescue Exception=>error
		$stderr.puts error
		error.backtrace.each{ | line | $stderr.puts "#{line}\n" }
	    end
	end

	c = Thread.current
	listenerid = session.add_message_listener do |message|
	    begin
		if message.body=="quit"
		    c.wakeup
		else
		    msg=message.body
		    if fax.failure
			if fax.is_affirmative?( msg )
			    fax.reset
			else
			    message.reply.set_body( "Ok, sorry things didn't work out.  You might try again later." ).send
			    exit 0
			    c.wakeup
			end
		    else
			fax.record_answer( msg )
		    end
		    if fax.complete?
			message.reply.set_body("Now sending your fax.\nI will message you once it is complete.\nYou can close this window if you wish.").send
			error=fax.send_fax
			if error.empty?
			    message.reply.set_body( "Fax was sent successfully, I'm off to send someone else's job now.\nTA TA, AU REVOIR, GOODBYE!!" ).send
			    exit 0
			else
			    fax.failure=true
			    message.reply.set_body( "Fax send failed.\nError returned was:\n#{error}\n\nDo you wish to retry?(Y/N)" ).send
			end
		    else
			question=fax.next_question
			message.reply.set_body( question  ).send if question
		    end
		end
	    rescue Exception=>e
		$stderr.puts e.to_s
		e.backtrace.each{ | line | $stderr.puts "#{line}\n" }
		c.wakeup
	    end
	end
	session.new_message("#{user}@talk.allmed.net").set_body( fax.next_question ).send
	Thread.stop
	session.release
    end

    def is_affirmative?( str )
	( str =~ /^Y/i ) != nil
    end

    def number_valid?
	if @fax_number.size == 7 || @fax_number.size == 10
	    return true
	else
	    return false
	end
    end

    def next_element
	return 'instructions' if ! @instructions
	return 'fax_number' if ! @fax_number
	return 'invalid_number' if ! number_valid?
	return 'cover_sheet'  if @cover_sheet.nil?
	return 'from_name'    if @from_name.nil? && @cover_sheet
	return 'to_name'      if @to_name.nil? && @cover_sheet
	return 'to_company'   if @to_company.nil? && @cover_sheet
	return 'comments'     if @comments.nil? && @cover_sheet
	return 'confirm'      if @confirm.nil?
	return nil
    end

    def get_element( element )
	if element == 'confirm'
	    return "Is the below correct? (Y/N)\n#{self.to_s}"
	else
	    ELEMENTS.each{ | el | return el[1] if el.first == element }
	end
	nil
    end

    def next_question
	return self.get_element( self.next_element )
    end

    def record_answer(answer)
	element = next_element
puts "setting #{element} to #{answer}"
	@last_answer_time = Time.now
	if element == 'cover_sheet'
	    @cover_sheet = is_affirmative?( answer )
	elsif element == 'invalid_number'
	    self.fax_number=answer
	elsif element == 'confirm'
	    if is_affirmative?( answer )
		@confirm = true
	    else
		reset
	    end
	else
	    self.method( element + '=' ).call( answer )
	end
    end

    def complete?
	next_element.nil? && ! @failure
    end


    def send_fax
	command="/usr/bin/gs -q -sDEVICE=tiffg3 -dNOPAUSE -sOutputFile=#{NAS::LocalConfig::FAX_SPOOL_DIR}/fax-img.%03d "
	@page_count=0
	if @cover_sheet
	    command+="#{NAS::LocalConfig::FAX_SPOOL_DIR}/cs.ps "
	    @page_count=1
	end
	if @fax_number.size == 10
	    number = '90,1' + @fax_number.to_s
	else
	    number = '90' + @fax_number.to_s
	end
	Dir.glob( "fax-img.*" ).each{ | f |
	    @page_count+=1
	    command+="#{f} "
	}

	if @cover_sheet
	    sheet=NAS::Fax::CoverSheet.new( self )
	    sheet.save_to( "#{NAS::LocalConfig::FAX_SPOOL_DIR}/cs.ps" )
	end

	command += "#{@file_name} < /dev/null"

	puts command
	`#{command}`

	Dir.chdir( NAS::LocalConfig::FAX_SPOOL_DIR )
	command = "efax -l '573 782 3889' -d /dev/fax -t T#{number} "
	Dir.glob( "fax-img.*" ).each{ | f |
	    command+="#{f} "
	}
	result=`#{command}`
	$stderr.puts result

	Dir.glob( "fax-img.*" ).each{ | f |
	    File.unlink(f)
	}
	case $?.exitstatus
	when 0 then return ''
	when 1 then return 'The dialed number was busy'
	when 2 then return 'Unknown failure'
	when 3 then return 'Modem  protocol  error, expected response was not recieved'
	when 4 then return 'The modem is not responding.  Have system administrator reset it'
	when 5 then return 'Program terminated unexpectedly'
	else
	    return 'Unknown status code was returned'
	end
    end


end # class FAX

end # module NAS

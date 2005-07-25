#!/usr/bin/ruby

require 'net/smtp'
require 'base64'
require 'nas/inv/sales_report'
require 'nas/nntp'
require 'nas/local_config'
require 'cgi'

s = NAS::Net::NNTP.new( NAS::LocalConfig::NNTP_REPORTS_SERVER )

host = `hostname --long`

msgid = String.new('<')
for i in 0..35
    msgid << rand(26)+97
end

boundary ='------------060206040805030707000202'
msgid += '@' + host.chomp + '>'

if ARGV[0]
    date = Time.new - ( 86400 * ARGV[0].to_i )
else
    date = Time.new - 86400 
end
report = NAS::INV::SalesReport.new( date )
report_name = 'JC_Store_' + date.strftime("%m-%d-%Y") + '.pdf'

msg=<<EOS
From: #{NAS::LocalConfig::LOCATION_NAME} <#{NAS::LocalConfig::LOCATION_EMAIL}>
Newsgroups: allmed.stores.reports
Organization: Alliance Medical
Date: #{CGI::rfc1123_date(date)}
Subject: #{date.strftime("%Y-%m-%d")} #{NAS::LocalConfig::LOCATION_NAME} #{ report.total_sales }
User-Agent: Mozilla/5.0 (X11; U; Linux i686; en-US; rv:1.4) Gecko/20030624
X-Accept-Language: en-us, en
MIME-Version: 1.0
Content-Type: multipart/mixed;
 boundary="#{boundary}"


This is a multi-part message in MIME format.

--#{boundary}
Content-Type: text/html; charset=us-ascii; format=flowed
Content-Transfer-Encoding: 7bit\r\n

#{report.html}

--#{boundary}
Content-Type: application/pdf;
 name="#{report_name}"
Content-Transfer-Encoding: base64
Content-Disposition: attachment;
 filename="#{report_name}"

EOS

Base64.encode64( report.pdf ).each_line{ | line |
    msg+=line.chomp
    msg+="\r\n"
}
msg += '--' + boundary + '---'

if ARGV[0]
    f = File.new( '/tmp/report.pdf',"w" )
    f.write( report.pdf )
    f.close
end

res = s.post( msg )

puts res if res[0..2] != '240'


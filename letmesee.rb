$KCODE = 'e'

require 'nkf'
require 'eb'
require 'cgi'

LetMeSee_VERSION = '0.2.0'

# for HTML output
class String
  def html_output
    str = CGI.escapeHTML( self )
    str = str.gsub(/\\&lt;/, '<').gsub(/\\&gt;/, '>').gsub(/\\&quot;/, '"')
    str = str.gsub(/<a dummy>(.+?)<\/a (.+?)>/){"<a #{$2}>#{$1}</a>"}
    return str
  end
end

# let me see...
class LetMeSee
  attr_reader :dictlist, :dict, :query, :type, :maxhit, :bookid, :book, :page
  attr_reader :offset, :bookname, :bookpath, :bookdir, :fontsize, :code

  PATH = File::dirname( __FILE__ )

  def LetMeSee::version
    LetMeSee_VERSION
  end

  def version
    LetMeSee::version
  end

  def initialize
    load_conf
    @cgi = CGI::new
    @query = NKF.nkf('-e', @cgi['query'][0] || '')
    @dict = @cgi['dict']
    @type = @cgi['type'][0]
    @maxhit = @cgi['maxhit'][0].to_i
    @book = @cgi['book'][0].to_i
    @page = @cgi['page'][0].to_i
    @offset = @cgi['offset'][0].to_i
    @code = @cgi['code'][0].to_i
    @bookname = []		# eg. '¹­¼­±ñ¡¡Âè»ÍÈÇ'
    @bookpath = []		# eg. '/mnt/cdrom'
    @bookdir = []		# eg. 'koujien'
    @bookid = []
    @dictlist.each do |dictlist|
      b=EB::Book.new
      b.bind(dictlist)
      0.upto(b.subbook_count-1) do |i|
	@bookname.push(b.title(i))
	@bookpath.push(dictlist)
	@bookdir.push(b.directory(i))
	@bookid.push(i)
      end
    end
  end

  def load_conf
    eval( File::open( "#{PATH}/config.rb" ){|f| f.read }.untaint )
    @fontsize = 16 unless @fontsize
  end

  def search (book)
    b = EB::Book.new
    b.bind(self.bookpath[book])
    b.hookset = self.hookset(book)
    b.set(self.bookid[book])
    items = b.send(type, query, maxhit ).uniq
    return items
  end

  def content (book, page, offset)
    b = EB::Book.new
    b.bind(self.bookpath[book])
    b.hookset = self.hookset(book)
    b.set(self.bookid[book])
    return b.content(EB::Position.new(page, offset))
  end

  def gaiji_w (book, code)
    b = EB::Book.new
    b.bind(self.bookpath[book])
    b.set(self.bookid[book])
    b.fontcode = fontcode(self.fontsize)
    print "Content-Type: image/x-xbitmap\n\n"
    puts b.get_widefont(code).to_xbm
  end

  def gaiji_n (book, code)
    b = EB::Book.new
    b.bind(self.bookpath[book])
    b.set(self.bookid[book])
    b.fontcode = fontcode(self.fontsize)
    print "Content-Type: image/x-xbitmap\n\n"
    puts b.get_narrowfont(code).to_xbm
  end

  def fontcode (size)
    case size
      when 16 then return EB::FONT_16
      when 24 then return EB::FONT_24
      when 30 then return EB::FONT_30
      when 48 then return EB::FONT_48
      else return EB::FONT_16
    end
  end

  def hookset (book)
    h = EB::Hookset.new
    h.register(EB::HOOK_NEWLINE) do |eb2,argv|
      "\\<br\\>\n"
    end
    h.register(EB::HOOK_WIDE_FONT) do |eb2,argv|
      format('\<img src=\"img.rb?book=%d&type=gaiji_w&code=%d\" alt=\"_\" width=\"%d\" height=\"%d\"\>',book, argv[0], self.fontsize, self.fontsize)
    end
    h.register(EB::HOOK_NARROW_FONT) do |eb2,argv|
      format('\<img src=\"img.rb?book=%d&type=gaiji_n&code=%d\" alt=\"_\" width=\"%d\" height=\"%d\"\>',book, argv[0], self.fontsize/2, self.fontsize)
    end
    h.register(EB::HOOK_BEGIN_EMPHASIS) do |eb2,argv|
      '\<strong\>'
    end
    h.register(EB::HOOK_END_EMPHASIS) do |eb2,argv|
      '\</strong\>'
    end
    h.register(EB::HOOK_BEGIN_SUBSCRIPT) do |eb2,argv|
      '\<sub\>'
    end
    h.register(EB::HOOK_END_SUBSCRIPT) do |eb2,argv|
      '\</sub\>'
    end
    h.register(EB::HOOK_BEGIN_SUPERSCRIPT) do |eb2,argv|
      '\<sup\>'
    end
    h.register(EB::HOOK_END_SUPERSCRIPT) do |eb2,argv|
      '\</sup\>'
    end
    h.register(EB::HOOK_BEGIN_NO_NEWLINE) do |eb2,argv|
      '\<span class=\"nonewline\"\>'
    end
    h.register(EB::HOOK_END_NO_NEWLINE) do |eb2,argv|
      '\</span\>'
    end
    h.register(EB::HOOK_BEGIN_REFERENCE) do |eb2,argv|
      '\<span class=\"reference\"\>\<a dummy\>'
    end
    h.register(EB::HOOK_END_REFERENCE) do |eb2,argv|
      dictlist = ''
      self.dict.each do |dict|
	dictlist += "&dict=#{dict.to_i}"
      end
      format('\</a href=\"./?book=%d&type=reference&page=%d&offset=%d%s\"\>\</span\>',book, argv[1], argv[2], dictlist)
    end
    h.register(EB::HOOK_BEGIN_NO_NEWLINE) do |eb2,argv|
      '\<span class=\"nonewline\"\>'
    end
    return h
  end
end

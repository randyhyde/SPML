//
//  ACSet.swift
//  SPML



//--------------------------------------------
//
// ASCII character set functions.
//
// Similar in operation to Swift's Set<Character>
// except these functions only work for ASCII
// characters (and use a fast bit-array set data
// structure for implementation).
//
// To allow generic character set matching, this
// set must conform to the CharacterContaining protocol.

@frozen
public struct ACSet
{
   // Bit array 0..127 representing membership
   // in the ASCII character set class.
   //
   // Bits 0–63 → lo; 64–127 → hi
   
   @usableFromInline var lo: UInt64 = 0
   @usableFromInline var hi: UInt64 = 0

   @inlinable
   public init()
   {
   }

   /**
   ACSet.init( _ s:String ) --
   Build an ACSet from a character string.
   Ignores any non-ASCII chars in the string.
   
   - parameter s: String to construct the initial ACSet from
    
   - Author: Randall Hyde
   - Complexity: O(n) in the length of the string
   - Usage: someacsetVar = ACSet( string )
   */

   @inlinable
   public init( _ s: String )
   {
      unionStr(s)
   }

   /**
   ACSet.init( _ ch:Character ) --
   Build a singleton set from a single character.
   Ignores the character if it is non-ASCII.
   
   - parameter ch: Character to construct the initial ACSet from
    
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage: someacsetVar = ACSet( character )
   */

   @inlinable
   public init( _ ch: Character )
   {
      unionChar(ch)
   }

   // MARK: - Mutating set ops

   /**
   unionStr( _ s:String ) --
   Union a string of ASCII characters into an existing set.
   Ignores any non-ASCII characters.
   
   - parameter s: String to add to the ACSet
    
   - Author: Randall Hyde
   - Complexity: O(n) in the length of the string
   - Usage: someACSet.unionStr( s )
   */
      
   @inlinable
   public mutating func unionStr( _ s: String )
   {
      // Fast path: work over UTF-8 bytes; ignore non-ASCII (>= 128)
      
      for b in s.utf8
      {
         if b < 128 { setBit(b) }
      }
   }

   /**
   unionChar( _ ch:Character ) --
   Union an ASCII character into an existing set.
   Ignores any non-ASCII character.
   
   - parameter ch: Character to add to the ACSet
    
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage: someACSet.unionChar( ch )
   */
   
   @inlinable
   public mutating func unionChar( _ ch: Character )
   {
      if let v = ch.asciiValue
      {
         setBit(v)
      }
   }

   /**
   union( _ acset:ACSet ) --
   Union two ACSets
   
   - parameter acset: ACSet to union into self
    
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage: someACSet.union( acset )
   */

   @inlinable
   public mutating func union( acset: ACSet )
   {
      lo |= acset.lo
      hi |= acset.hi
   }

   /**
   subtract( _ acset:ACSet ) --
   Compute the difference of two ACSets
   
   - parameter acset: ACSet to subtract from self
    
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage: someACSet.subtract( acset )
   */
   
   @inlinable
   public mutating func subtract( acset: ACSet )
   {
      lo &= ~acset.lo
      hi &= ~acset.hi
   }

   /**
   intersection( _ acset:ACSet ) --
   Compute the intersection of two ACSets
   
   - parameter acset: ACSet to intersect with self
    
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage: someACSet.intersection( acset )
   */
   
   @inlinable
   public mutating func intersection( acset: ACSet )
   {
      lo &= acset.lo
      hi &= acset.hi
   }

   /**
   complement() --
   Compute the complement (inverse) of an ACSet
   
    
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage: someACSet.complement( )
   */

   @inlinable
   public mutating func complement()
   {
      lo = ~lo
      hi = ~hi
   }

   // MARK: - Queries

   /**
   contains( _ c:Character ) --
   Test for set membership. Returns true if ch
   is present in self, false otherwise.
   
   - parameter c: Character to test.
   - returns: Bool
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage: someACSet.contains( ch  )
   - Also see <=> operator.
   */

   @inline(__always)
   public func contains( _ c: Character ) -> Bool
   {
      guard let v = c.asciiValue else { return false }
      return contains(v)
   }

   // MARK: - Private helpers

   @inline( __always )
   @usableFromInline
   mutating func setBit( _ v: UInt8 )
   {
      // v ∈ [0,127]
      if v < 64
      {
         lo |= (1 as UInt64) << UInt64(v)
      }
      else
      {
         hi |= (1 as UInt64) << UInt64(v &- 64)
      }
   }

   @inline(__always)
   @usableFromInline
   func contains( _ v: UInt8 ) -> Bool
   {
      if v < 64
      {
         return (lo & ((1 as UInt64) << UInt64(v))) != 0
      }
      else
      {
         return (hi & ((1 as UInt64) << UInt64(v &- 64))) != 0
      }
   }
}



  // MARK: - Pattern extension

extension Pattern
{
   // Here are some useful character sets this code
   // uses.
   //
   // 1. decimalDigitsACSet- The ASCII decimal digits.
   //    Note that Swift's isDigit method accepts other
   //    forms of digits beyond the ASCII character set;
   //    this set provides a limited version for ASCII-
   //    onloy matches.
   //
   // 2. hexDigitsACSet- ASCII hexadecimal digits.
   //
   // 3. alphaACSet- The ASCII alphabetic characters.
   //
   // 4. alphaNumACSet- The ASCII alphanumeric characters.
   //
   // 5. identifierACSet- Characters allowed in a C-style
   //    identifier after the first character.
   //
   // 6. idStartACSet- Characters allowed as the first
   //    character in a C-style identifier.
   
   public static let decimalDigitsACSet =
      ACSet( "0123456789" )
                     
   public static let hexDigitsACSet =
      ACSet( "0123456789abcdefABCDEF" )
                     
   public static let alphaACSet =
      ACSet(
         "abcdefghijklmnopqrstuvwxyz" +
         "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
      )
      
   public static let alphaNumACSet =
      ACSet(
         "0123456789" +
         "abcdefghijklmnopqrstuvwxyz" +
         "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
      )
      
   public static let identifierACSet =
      ACSet(
         "_" +
         "0123456789" +
         "abcdefghijklmnopqrstuvwxyz" +
         "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
      )
      
   public static let idStartACSet =
      ACSet(
         "_" +
         "abcdefghijklmnopqrstuvwxyz" +
         "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
      )
      
      
      
   //-----------------------------------------
   //
   // acset functions
   // Match characters in ASCII character sets
   // oneACSet(cs) matches exactly one character from cs
   // peekACSet(cs) Peeks ahead for one char from cs
   // upToACSet(cs) Scans to next char in cs
   // zeroOrOneACSet(cs) matches exactly one character from cs
   // nACSet(cs,cnt) matches exactly cnt characters from cs
   // nToMACset(cs n, m) matches minimum n characters
   //                    and maximum m characters from cs.
   // zeroOrMoreACSet( cs )  Matches zero or more chars from cs.
   // oneOrMoreChar( cs )  Matches one or more chars from cs.
   //

   /**
   oneACSet(\_:\_: )->Bool --
   Matches a single character from an ASCII character set.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneACSet( cs  ){ additional pattern matching functions }
   */

   @inline(__always) // Questionable if this is worth it.
   public final func oneACSet
   (
      _ cs   : ACSet,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let save = cursor
      guard cursor < endStr
      else
      {
         return false
      }

      let ch = haystack[cursor]
      if let b = ch.asciiValue, cs.contains(b)
      {
         incCursor()
         if tailGate(tail)
         {
            return true
         }
      }

      cursor = save
      return false
   }


   /**
   oneACSet(\_:capture:\_: )->Bool --
   Matches a single character from an ASCII character set.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter capture:Substring; (overloaded version) Places matched char here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneACSet( cs, capture:capture  ){ additional pattern matching functions }
   */

   @inline(__always)
   public final func oneACSet
   (
      _ cs       : ACSet,
      capture    : RefSubstring,
      _ tail     : PatClosure = { true }
   ) -> Bool
   {
      let save = cursor
      guard cursor < endStr
      else
      {
         return false
      }

      // Fast ASCII membership test (avoid full Character work if not ASCII).
      
      let ch = haystack[cursor]
      guard let b = ch.asciiValue, cs.contains(b)
      else
      {
         return false
      }

      // Consume exactly one character (ASCII ⇒ one grapheme).
      
      incCursor()

      capture.s = haystack[save...save]
      if tailGate(tail)
      {
         return true
      }

      // Backtrack on failure.
      
      cursor = save
      return false
   }

        
   /**
   oneACSet_peek(\_:\_: )->Bool --
   Peeks one character ahead to match a character from an ASCII character set,
   without consuming it during the match.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  oneACSet_peek( cs  ){ additional pattern matching functions }
   */
   
   @inlinable
   @inline(__always)
   public final func oneACSet_peek
   (
      _ cs   : ACSet,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      guard cursor < endStr
      else
      {
         return false
      }

      // Avoid full Character machinery when possible.
      
      let ch = haystack[cursor]
      guard let b = ch.asciiValue, cs.contains(b)
      else
      {
         return false
      }

      // Do not advance cursor; just try the tail.
      
      return tailGate(tail)
   }

        
   /**
   oneACSet_peek(\_:capture:\_: )->Bool --
   Peeks one character ahead to match a character from an ASCII character set,
   without consuming it during the match.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1).
   - Usage:  oneACSet_peek( cs, capture:capture  ){ additional pattern matching functions }
   */
   
   @inlinable
   @inline(__always)
   public final func oneACSet_peek
   (
      _ cs      : ACSet,
      capture   : RefSubstring,
      _ tail    : PatClosure = { true }
   ) -> Bool
   {
      let save = cursor
      guard cursor < endStr
      else
      {
         return false
      }

      // Cheap ASCII membership test; do not advance cursor.
      
      let ch = haystack[cursor]
      guard let b = ch.asciiValue, cs.contains(b)
      else
      {
         return false
      }

      // Peek: do not move cursor; just try the tail at the same position.
      
      capture.s = haystack[save...save]   // capture the single matched character
      return tailGate(tail)
   }

   
   
   //-----------------------------------------------------------------------
   
   /**
   nTomACSet(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a character in the ACSet.
   
   - parameter cs: ACSet; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomACSet( cs, n:n, m:m  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */

   public final func nTomACSet
   (
      _ cs   : ACSet,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // 1) Consume at least n characters from cs
      
      var count = 0
      while count < n
      {
         guard cursor < endStr
         else
         {
            // If we exceed the length of haystack before
            // matching n copies, fail:
            
            return restoreIndexes(false, saveStart, saveEnd)
         }

         // See if the current character in haystack is
         // a member of the ACSet:
         
         let ch = haystack[cursor]
         guard let b = ch.asciiValue, cs.contains(b)
         else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }

         incCursor()
         count &+= 1
      }

      // fence = minimum we must keep after backtracking (exactly n)
      
      let fence = n

      // 2) Greedily consume up to m total (no harm if n == m)
      
      while count < m
      {
         guard cursor < endStr
         else
         {
            break
         }

         let ch = haystack[cursor]
         guard let b = ch.asciiValue, cs.contains(b)
         else
         {
            break
         }

         incCursor()
         count &+= 1
      }

      // 3) Try the tail; if it fails, backtrack down to fence
      
      var matched = tailGate(tail)
      if !matched
      {
         while count > fence
         {
            count &-= 1
            decCursor()

            if tailGate(tail)
            {
               matched = true
               break
            }
         }
      }

      // Preserve your final gate: require at least fence and !failFence
      
      let result = matched && (count >= fence) && !failFence
      return restoreIndexes(result, saveStart, saveEnd)
   }

   
   /**
   nTomACSet_lazy(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a character in the ACSet. Lazy evaluation
   
   - parameter cs: ACSet; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomACSet_lazy( cs, n:n, m:m ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
         For lazy evaluation, after matching n characters, it calls the trailing closure and matches up
         to m characters as backtracking occurs.
   */
   


   public final func nTomACSet_lazy
   (
      _ cs   : ACSet,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // 1) Consume at least n from the set
      var count = 0
      while count < n
      {
         guard cursor < endStr
         else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }

         let ch = haystack[cursor]
         guard let b = ch.asciiValue, cs.contains(b)
         else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }

         incCursor()
         count &+= 1
      }

      // 2) Lazy strategy: try the tail first; if it fails and
      //    count < m, consume one more and retry
      
      var matched = false
      while true
      {
         if tailGate(tail)
         {
            matched = true
            break
         }

         // Stop if we've already consumed the maximum allowed
         
         guard count < m
         else
         {
            break
         }

         // Try to consume one more from the set, then retry tail
         
         guard cursor < endStr
         else
         {
            break
         }

         let ch = haystack[cursor]
         guard let b = ch.asciiValue, cs.contains(b)
         else
         {
            break
         }

         incCursor()
         count &+= 1
      }

      let result = matched && (count <= m)
      return restoreIndexes(result, saveStart, saveEnd)
   }


   /**
   nTomACSet_peek(\_:n:m:\_: )->Bool --
   Matches between n and m copies of a character in the ACSet. Does not consume matched chars.
   
   - parameter cs: ACSet; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomACSet_peek( cs, n:n, m:m  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */

   public final func nTomACSet_peek
   (
      _ cs   : ACSet,
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Use a local index so we don't touch `cursor` during the peek.
      
      var i     = saveStart
      var count = 0

      // 1) Ensure at least n characters from the set.
      
      while count < n
      {
         guard i < endStr
         else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }

         let ch = haystack[i]
         guard let b = ch.asciiValue, cs.contains(b)
         else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }

         haystack.formIndex(after: &i)
         count &+= 1
      }

      // 2) Optionally scan up to m (does not affect cursor;
      //    preserves original behavior).
      
      if n < m
      {
         while count < m
         {
            guard i < endStr
            else
            {
               break
            }

            let ch = haystack[i]
            guard let b = ch.asciiValue, cs.contains(b)
            else
            {
               break
            }

            haystack.formIndex(after: &i)
            count &+= 1
         }
      }

      // 3) Peek: do not consume; try the tail at the original position.
      
      let result = tailGate(tail)
      return restoreIndexes(result, saveStart, saveEnd)
   }

  
   /**
   nTomACSet(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a character in the ACSet.
   
   - parameter cs: ACSet; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomACSet( cs, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */

   @inlinable
   @inline(__always)
   public final func nTomACSet
   (
      _ cs      : ACSet,
      n         : Int,
      m         : Int,
      capture   : RefSubstring,
      _ tail    : PatClosure = { true }
   ) -> Bool
   {
      let start = cursor

      return nTomACSet(cs, n: n, m: m)
      {
         capture.s = haystack[start..<cursor]  // ACSet span only
         return tailGate( tail )
      }
   }

  
   /**
   nTomACSet_lazy(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a character in the ACSet. Lazy matching. Captures matched text.
   
   - parameter cs: ACSet; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomACSet_lazy( cs, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   @inlinable
   @inline(__always)
   public final func nTomACSet_lazy
   (
      _ cs      : ACSet,
      n         : Int,
      m         : Int,
      capture   : RefSubstring,
      _ tail    : PatClosure = { true }
   ) -> Bool
   {
      let start = cursor

      return nTomACSet_lazy(cs, n: n, m: m)
      {
         capture.s = haystack[start..<cursor]
         return tailGate( tail )
      }
   }

   
   /**
   nTomACSet_peek(\_:n:m:capture:\_: )->Bool --
   Matches between n and m copies of a character in the ACSet. Does not consume matched chars.
   
   - parameter cs: ACSet; The charactertset to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomACSet_peek( cs, n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   


   public final func nTomACSet_peek
   (
      _ cs      : ACSet,
      n         : Int,
      m         : Int,
      capture   : RefSubstring,
      _ tail    : PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Walk with a local index; do not mutate `cursor`.
      
      var i     = saveStart
      var count = 0

      // 1) Ensure at least n characters from the set.
      
      while count < n
      {
         guard i < endStr
         else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }

         let ch = haystack[i]
         guard let b = ch.asciiValue, cs.contains(b)
         else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }

         haystack.formIndex(after: &i)
         count &+= 1
      }

      // 2) Optionally scan up to m (still peeking).
      
      if n < m
      {
         while count < m
         {
            guard i < endStr
            else
            {
               break
            }

            let ch = haystack[i]
            guard let b = ch.asciiValue, cs.contains(b)
            else
            {
               break
            }

            haystack.formIndex(after: &i)
            count &+= 1
         }
      }

      // 3) Peek: run tail at original position;
      //    on success, capture the span.
      
      capture.s = haystack[saveStart..<i]
      return
         restoreIndexes(
            tailGate(tail),
            saveStart,
            saveEnd
         )
   }


   //----------------------------------------------------------
   
   /**
   zeroOrOneACSet(\_:\_: )->Bool --
   Optionally matches a character from a character set.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneACSet( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneACSet
   (
      _ cs           :ACSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet(
                  cs,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneACSet
   
   
   /**
   zeroOrOneACSet_lazy(\_:\_: )->Bool --
   Optionally matches a character from a character set. Lazy matching.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneACSet( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneACSet_lazy
   (
      _ cs           :ACSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_lazy(
                  cs,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneACSet_lazy
   
   
   
   /**
   zeroOrOneACSet_peek(\_:\_: )->Bool --
   Optionally matches a character from a character set. Does not consume matched characters.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneACSet( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneACSet_peek
   (
      _ cs           :ACSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_peek(
                  cs,
                  n              :0,
                  m              :1,
                  tail
             )
   } // end zeroOrOneACSet_peek
   
   
   /**
   zeroOrOneACSet(\_:capture:\_: )->Bool --
   Optionally matches a character from a character set.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneACSet( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneACSet
   (
      _ cs           :ACSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet(
                  cs,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneACSet
   
   /**
   zeroOrOneACSet_lazy(\_:capture:\_: )->Bool --
   Optionally matches a character from a character set. Lazy matching.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneACSet_lazy( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOneACSet_lazy
   (
      _ cs           :ACSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_lazy(
                  cs,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOneACSet_lazy
   
   
   
   
   /**
   zeroOrOneACSet_peek(\_:capture:\_: )->Bool --
   Optionally matches a character from a character set. Does not consume matched chars.
   Captures matched chars.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter capture:Substring; Receives matched characters here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or one occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrOneACSet_peek( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomChar call with n=0 and m=1.
   */
   @inline( __always )
   public final func zeroOrOneACSet_peek
   (
      _ cs           :ACSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let result =
            nTomACSet_peek(
                  cs,
                  n              :0,
                  m              :1,
                  capture        :capture,
                  tail
             )
      return result
   } // end zeroOrOneACSet_peek


   //-------------------------------------------------------------------------
   
   /**
   zeroOrMoreACSet\_:\_: )->Bool --
   Optionally matches zero or more characters from an ASCII character set.
   
   - parameter cs: ACSet; The character setto match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreACSet( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreACSet
   (
      _ cs           :ACSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet(
                  cs,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreACSet
   
   /**
   zeroOrMoreACSet_lazy\_:\_: )->Bool --
   Optionally matches zero or more characters from an ASCII character set. Lazy matching.
   
   - parameter cs: ACSet; The character setto match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreACSet( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreACSet_lazy
   (
      _ cs           :ACSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_lazy(
                  cs,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreACSet_lazy
   
   
   /**
   zeroOrMoreACSet_peek\_:\_: )->Bool --
   Optionally matches zero or more characters from an ASCII character set. Does not consume matched chars.
   
   - parameter cs: ACSet; The character setto match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreACSet_peek( cs, ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreACSet_peek
   (
      _ cs           :ACSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_peek(
                  cs,
                  n              :0,
                  m              :Int.max,
                  tail
             )
   } // end zeroOrMoreACSet_peek
   
   
   /**
   zeroOrMoreACSet\_:capture\_: )->Bool --
   Optionally matches zero or more characters from an ASCII character set. Captures matched text.
   
   - parameter cs: ACSet; The character setto match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreACSet( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreACSet
   (
      _ cs           :ACSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet(
                  cs,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreACSet
   
   /**
   zeroOrMoreACSet_lazy\_:capture\_: )->Bool --
   Optionally matches zero or more characters from an ASCII character set. Lazy Matching.
   Captures matched text.
   
   - parameter cs: ACSet; The character setto match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreACSet_lazy( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreACSet_lazy
   (
      _ cs           :ACSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_lazy(
                  cs,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreACSet_lazy
   
   /**
   zeroOrMoreACSet_peek\_:capture:\_: )->Bool --
   Optionally matches zero or more characters from an ASCII character set. Does not consume matched chars.
   
   - parameter cs: ACSet; The character setto match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches zero or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  zeroOrMoreACSet_peek( cs, capture:capture ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMoreACSet_peek
   (
      _ cs           :ACSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_peek(
                  cs,
                  n              :0,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMoreACSet_peek
   

   //----------------------------------------------------------
   
    
   /**
   oneOrMoreACSet(\_:\_: )->Bool --
   Optionally matches one or more characters from an ASCII character set.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreACSet( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreACSet
   (
      _ cs           :ACSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet(
                  cs,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreACSet
   
   /**
   oneOrMoreACSet_lazy(\_:\_: )->Bool --
   Optionally matches one or more characters from an ASCII character set. Lazy matching.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreACSet_lazy( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreACSet_lazy
   (
      _ cs           :ACSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_lazy(
                  cs,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreACSet_lazy
   
   
   /**
   oneOrMoreACSet_peek(\_:\_: )->Bool --
   Optionally matches one or more characters from an ASCII character set.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreACSet_peek( cs  ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreACSet_peek
   (
      _ cs           :ACSet,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_peek(
                  cs,
                  n              :1,
                  m              :Int.max,
                  tail
             )
   } // end oneOrMoreACSet_peek
   
   /**
   oneOrMoreACSet(\_:capture:\_: )->Bool --
   Optionally matches one or more characters from an ASCII character set.
   Captures matched text.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreACSet( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreACSet
   (
      _ cs           :ACSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet(
                  cs,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreACSet
   
   /**
   oneOrMoreACSet_lazy(\_:capture:\_: )->Bool --
   Optionally matches one or more characters from an ASCII character set. Lazy matching.
   Captures matched text.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreACSet_lazy( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreACSet_lazy
   (
      _ cs           :ACSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_lazy(
                  cs,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreACSet_lazy
      
  
   /**
   oneOrMoreACSet_peek(\_:capture:\_: )->Bool --
   Optionally matches one or more characters from an ASCII character set.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  oneOrMoreACSet_peek( cs, capture:capture  ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMoreACSet_peek
   (
      _ cs           :ACSet,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_peek(
                  cs,
                  n              :1,
                  m              :Int.max,
                  capture        :capture,
                  tail
             )
   } // end oneOrMoreACSet_peek
 
 
   //-------------------------------------------------------------------------
   
   /**
   nACSet(\_:n:\_: )->Bool --
   Optionally matches n characters from an ASCII character set.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nACSet( cs, n:n ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=1 and m=n.
   */
   
   @inline( __always )
   public final func nACSet
   (
      _ cs           :ACSet,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet(
                  cs,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nACSet
   
   
   /**
   nACSet_peek(\_:n:\_: )->Bool --
   Optionally matches n characters from an ASCII character set. Does not consume characters.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nACSet_peek( cs, n:n ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=1 and m=n.
   */
   
   @inline( __always )
   public final func nACSet_peek
   (
      _ cs           :ACSet,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_peek(
                  cs,
                  n              :n,
                  m              :n,
                  tail
             )
   } // end nACSet_peek
   


   /**
   nACSet(\_:n:capture:\_: )->Bool --
   Optionally matches n characters from an ASCII character set. Captures matched text.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter n: Int; Number of characters to match.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nACSet( cs, n:n, capture:capture ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=1 and m=n.
   */
   
   @inline( __always )
   public final func nACSet
   (
      _ cs           :ACSet,
      capture        :RefSubstring,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet(
                  cs,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nACSet
   
   /**
   nACSet_peek(\_:n:capture:\_: )->Bool --
   Optionally matches n characters from an ASCII character set. Does not consume characters.
   Captures matched text.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter n: Int; Number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches one or more occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nACSet_peek( cs, n:n, capture:capture ){ additional pattern matching functions }
   - note: Equivalent to nTomACset call with n=1 and m=n.
   */
   
   @inline( __always )
   public final func nACSet_peek
   (
      _ cs           :ACSet,
      capture        :RefSubstring,
      n              :Int,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomACSet_peek(
                  cs,
                  n              :n,
                  m              :n,
                  capture        :capture,
                  tail
             )
   } // end nACSet_peek
         

   //-------------------------------------------------------------------------
   
     
   /**
   upToACSet(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in an ASCII
   character set.
   Fails if it cannot a character in the set.
   
   - parameter cs: ACSet; The character set to match against.
    - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from ACSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToACSet cs  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToACSet
   (
      _ cs        :ACSet,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      // Note that this code has not consumed the
      // matched character at this point.
      
      result = cursor < endStr // true if matched.
      if result    // True if we matched.
      {
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToACSet
        
   /**
   upToACSet_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in an ASCII
   character set.
   Fails if it cannot a character in the set.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from ACSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToACSet_peek( cs  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToACSet_peek
   (
      _ cs        :ACSet,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      // Note that this code has not consumed the
      // matched character at this point.
      
      result = cursor < endStr // true if matched.
      if result    // True if we matched.
      {
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToACSet_peek
     
   /**
   upToACSet(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in an ASCII
   character set.
   Fails if it cannot a character in the set.
   Captures matched text.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from ACSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToACSet( cs, capture:capture  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToACSet
   (
      _ cs        :ACSet,
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      // Note that this code has not consumed the
      // matched character at this point.
      
      result = cursor < endStr // true if matched.
      if result    // True if we matched.
      {
         capture.s = haystack[ saveStart..<cursor ]
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToACSet
     
   
   /**
   upToACSet_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in an ASCII
   character set.
   Fails if it cannot a character in the set.
   Captures matched text.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from ACSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToACSet_peek( cs, capture:capture  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func upToACSet_peek
   (
      _ cs        :ACSet,
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false
      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      // Note that this code has not consumed the
      // matched character at this point.
      
      result = cursor < endStr // true if matched.
      if result    // True if we matched.
      {
         capture.s = haystack[ saveStart..<cursor ]
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end upToACSet_peek



   //-----------------------------------------------------------------------
   
   /**
   thruACSet(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set. Consumes the matched character.
   Fails if it cannot a character in the set.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToCSet cs  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func thruACSet
   (
      _ cs:ACSet,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false


      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      result   = cursor < endStr
      if result
      {
         incCursor()         // Skip matched char
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruCSet
       
   
   /**
   thruACSet_peek(\_:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set. Consumes the matched character.
   Fails if it cannot a character in the set.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruACSet_peek( cs  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func thruACSet_peek
   (
      _ cs:ACSet,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false


      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      result   = cursor < endStr
      if result
      {
         cursor = saveStart         // Peeking, reset cursor.
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruACSet_peek
       
   /**
   thruACSet(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set. Consumes the matched character.
   Fails if it cannot a character in the set.
   Captures matched text.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  upToCSet( cs, capture:capture  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func thruACSet
   (
      _ cs:ACSet,
      capture     :RefSubstring,
      _ tail:PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false


      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      result   = cursor < endStr
      if result
      {
         incCursor()         // Skip matched char
         capture.s = haystack[ saveStart..<cursor ]
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruCSet
       
   
   /**
   thruACSet_peek(\_:capture:\_: )->Bool --
   Matches all characters from the current cursor position until it finds a certain character in a
   character set. Consumes no characters.
   Fails if it cannot a character in the set.
   Captures matched text.
   
   - parameter cs: ACSet; The character set to match against.
   - parameter capture: Substring; Receives matched characters.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if matches, and result from execution of trailing closure is also true, fails
      if characters from CSet are not in the remainder of the string or the trailing closure fails).
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  thruACSet_peek( cs, capture:capture  ){ additional pattern matching functions }
   - note: This function does not consume the matched character, only the characters up to
         the matched character.
   */
   
   public final func thruACSet_peek
   (
      _ cs:ACSet,
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     :Bool = false


      while
            cursor < endStr
         && !cs.contains(haystack[cursor])
      {
         incCursor()
      }
      
      result   = cursor < endStr
      if result
      {
         capture.s = haystack[ saveStart...cursor ]
         cursor = saveStart
         result = tailGate( tail )
      }
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   }// end thruACSet_peek
       




} // extension Pattern

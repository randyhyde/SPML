//
//  SpecialSets.swift
//  SPML

extension Pattern
{
   // WordChar Set functions
   // Word characters are letters, numbers, and underscores.
   //
   // Fast check for a word character, assumes it gets
   // ASCII characters most of the time, but still Unicode correct.
   
   @inline( __always )
   private func isWordChar(_ ch: Character) -> Bool
   {
       // Fast path: single-scalar ASCII
       
       if let scalar = ch.unicodeScalars.first, ch.unicodeScalars.count == 1
       {
           let v = scalar.value
           if v < 0x80  // ASCII is 0x00..0x7F
           {
               // 'A'–'Z' or 'a'–'z' (65-90 || 97-122)
               
               if (v >= 65 && v <= 90) || (v >= 97 && v <= 122)
               {
                   return true
               }
               // '0'–'9' (48-57)
               
               if v >= 48 && v <= 57
               {
                   return true
               }
               // '_' (95)
               
               if v == 95
               {
                   return true
               }
               return false
           }
       }

       // Slow path: full Unicode semantics. Note that "_"
       // was handled as ASCII.
       
       return ch.isLetter || ch.isNumber
   }



   /**
   oneWordChar(\_: )->Bool --
   Matches a single character that would belong to a word (letters, numbers, underscores).
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneWordChar(  ){ additional pattern matching functions }
   */
   
   @inline( __always )
   public final func oneWordChar
   (
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = cursor < endStr && isWordChar( haystack[ cursor ] )

      // Skip character and try matching the rest of
      // the string:
      
      if result
      {
         incCursor()
         result = tailGate( tail )
         
         // If tail succeeded, then extract
         // the captured string:
         
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end oneWordChar
   
   
   /**
   oneWordChar_peek(\_: )->Bool --
   Matches a single character that would belong to a word (letters, numbers, underscores).
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneWordChar_peek(  ){ additional pattern matching functions }
   */
   
   @inline( __always )
   public final func oneWordChar_peek
   (
      _ tail      :PatClosure = {true}
   )->Bool
   {
      var result     = cursor < endStr && isWordChar( haystack[ cursor ] )
      
      // Skip character and try matching the rest of
      // the string:
      
      if result
      {
         result = tailGate( tail )
         
         // If tail succeeded, then extract
         // the captured string:
         
      }
      return result
   } // end oneWordChar_peek
   
   /**
   oneWordChar(capture:\_: )->Bool --
   Matches a single character that would belong to a word (letters, numbers, underscores).
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneWordChar( capture:capture ){ additional pattern matching functions }
   */
   
   public final func oneWordChar
   (
      capture	   :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = cursor < endStr && isWordChar( haystack[ cursor ] )
      
      // Skip character and try matching the rest of
      // the string:
      
      if result
      {
         capture.s = haystack[saveStart...saveStart]
         incCursor()
         result = tailGate( tail )
         
         // If tail succeeded, then extract
         // the captured string:
         
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end oneWord
   
   /**
   oneWordChar_peek(capture:\_: )->Bool --
   Matches a single character that would belong to a word (letters, numbers, underscores).
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneWordChar_peek( capture:capture ){ additional pattern matching functions }
   */
   
   public final func oneWordChar_peek
   (
      capture	   :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = cursor < endStr && isWordChar( haystack[ cursor ] )

      // Skip character and try matching the rest of
      // the string:

      if result
      {
         capture.s = haystack[ saveStart...saveStart ]
         result = tailGate( tail )
      }
      return result
   } // end oneWordChar_peek

 
    /**
   oneNotWord(\_: )->Bool --
   Matches a single character that does belong to a word (letters, numbers, underscores).
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneNotWord( ){ additional pattern matching functions }
   */
   
   public final func oneNotWord
   (
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = cursor < endStr && !isWordChar( haystack[ cursor ] )
      
      // Skip character and try matching the rest of
      // the string:
      
      if result
      {
         incCursor()
         result = tailGate( tail )
         
         // If tail succeeded, then extract
         // the captured string:
         
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end oneNotWord
   
    /**
   oneNotWord_peek(\_: )->Bool --
   Matches a single character that does belong to a word (letters, numbers, underscores).
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneNotWord_peek( ){ additional pattern matching functions }
   */
   
   public final func oneNotWord_peek
   (
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = cursor < endStr && !isWordChar( haystack[ cursor ] )
      
      // Try matching the rest of the string:
      
      if result
      {
         result = tailGate( tail )
         
         // If tail succeeded, then extract
         // the captured string:
         
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end oeNotWord_peek
   
    /**
   oneNotWord(capture:\_: )->Bool --
   Matches a single character that does belong to a word (letters, numbers, underscores).
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneNotWord( capture:capture ){ additional pattern matching functions }
   */
   
   public final func oneNotWord
   (
      capture	   :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = cursor < endStr && !isWordChar( haystack[ cursor ] )
      
      // Skip character and try matching the rest of
      // the string:
      
      if result
      {
         capture.s = haystack[ saveStart...saveStart ]
         incCursor()
         result = tailGate( tail )
         
         // If tail succeeded, then extract
         // the captured string:
         
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end oneNotWord
    
   
    /**
   oneNotWord_peek(capture:\_: )->Bool --
   Matches a single character that does belong to a word (letters, numbers, underscores).
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneNotWord_peek( capture:capture ){ additional pattern matching functions }
   */
   
   public final func oneNotWord_peek
   (
      capture	   :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = cursor < endStr && !isWordChar( haystack[ cursor ] )
      
      // Try matching the string using tail:
      
      if result
      {
         capture.s = haystack[ saveStart...saveStart ]
         result = tailGate( tail )
         
         // If tail succeeded, then extract
         // the captured string:
         
      }
      if !result
      {
         cursor = saveStart
      }
      return result
   } // end oneNotWord
   
   // ------------------------------------------------------------------------
   
   /**
   nTomWordChar(n:m:\_: )->Bool --
   Matches between n and m copies of a word character.
   
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomWordChar( n:n, m:m  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   

 
   public final func nTomWordChar
   (
      n              : Int,
      m              : Int,
      _ tail         : PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Programmer errors
      
      assert(n >= 0 && m >= 0, "nTomWordChar requires non-negative bounds")
      assert(n <= m,           "nTomWordChar requires n ≤ m")

      var count = 0

      // ---- Phase 1: satisfy the minimum n ----
      
      while count < n
      {
         guard cursor < endStr, isWordChar(haystack[cursor]) else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // ---- Phase 2: greedy up to m ----
      
      while count < m, cursor < endStr, isWordChar(haystack[cursor])
      {
         incCursor()
         count &+= 1
      }

      // ---- Phase 3: tail + backtrack down to the fence (n) ----
      
      while true
      {
         if tailGate(tail)
         {
            return restoreIndexes(true, saveStart, saveEnd)
         }

         // Backtrack one char if above fence; otherwise fail
         
         guard count > n else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         decCursor()
         count &-= 1
      }
   }

   
   /**
   nTomWordChar_lazy(n:m:\_: )->Bool --
   Matches between n and m copies of a word character. Lazy evaluation
   
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomWordChar_lazy( n:n, m:m ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
  
   public final func nTomWordChar_lazy
   (
      n              : Int,
      m              : Int,
      _ tail         : PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Programmer errors
      
      assert(n >= 0 && m >= 0, "nTomWordChar_lazy requires non-negative bounds")
      assert(n <= m,           "nTomWordChar_lazy requires n ≤ m")

      var count = 0

      // ---- Phase 1: satisfy the minimum n ----
      
      while count < n
      {
         guard cursor < endStr, isWordChar(haystack[cursor]) else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }

      // ---- Phase 2 (lazy): try tail first; only consume more if tail fails ----
      
      while true
      {
         if tailGate(tail)
         {
            return restoreIndexes(true, saveStart, saveEnd)
         }

         // Tail failed; if we've reached m, we cannot consume more => fail
         
         guard count < m else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }

         // Consume one more word char and retry tail
         
         guard cursor < endStr, isWordChar(haystack[cursor]) else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         incCursor()
         count &+= 1
      }
   }

   
   /**
   nTomWordChar_peek(n:m:\_: )->Bool --
   Matches between n and m copies of a word character. Does not consume matched chars.
   
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomWordChar_peek( n:n, m:m  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   public final func nTomWordChar_peek
   (
      n              : Int,
      m              : Int,
      _ tail         : PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // Programmer errors
      assert(n >= 0 && m >= 0, "nTomWordChar_peek requires non-negative bounds")
      assert(n <= m,           "nTomWordChar_peek requires n ≤ m")

      // Check only the minimum: ensure at least n word chars starting at cursor
      
      var i    = cursor
      var seen = 0
      while seen < n
      {
         guard i < endStr, isWordChar(haystack[i]) else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         i = haystack.index( after: i )
         seen &+= 1
      }
      // Peeking: no need to check beyond n characters; it will pass
      // with n.

      // Peek semantics: do not advance cursor; just run tail
      
      let ok = tailGate(tail)
      return restoreIndexes(ok, saveStart, saveEnd)
   }




   /**
   nTomWordChar(n:m:capture:\_: )->Bool --
   Matches between n and m copies of a word character.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomWordChar( n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   @inline(__always)
   public final func nTomWordChar
   (
      n              : Int,
      m              : Int,
      capture        : RefSubstring,
      _ tail         : PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      var end       = cursor

      @inline(__always)
      func tail2() -> Bool
      {
          capture.s = haystack[saveStart..<cursor]

        // Mark end of the matched span *before* running the tail
        
         end = cursor
         return tail()
      }

      return nTomWordChar(n: n, m: m, tail2)
   }

 
  
   /**
   nTomWordChar_lazy(n:m:capture:\_: )->Bool --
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
   
   @inline(__always)
   public final func nTomWordChar_lazy
   (
      n              : Int,
      m              : Int,
      capture        : RefSubstring,
      _ tail         : PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor

      @inline(__always)
      func tail2() -> Bool
      {
         capture.s = haystack[saveStart..<cursor]
         return tailGate( tail )
      }

      return nTomWordChar_lazy(n: n, m: m, tail2)
   }

  
   
   /**
   nTomWordChar_peek(n:m:capture:\_: )->Bool --
   Matches between n and m copies of a character in the ACSet. Does not consume matched chars.
   Captures matched text.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter n: Int; Minimum number of characters to match.
   - parameter m: Int; Maximum number of characters to match.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if function matches between n and m occurrences, and the result from
         executing the trailing closure is also true.
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match string.
   - Usage:  nTomACSet_peek( n:n, m:m, capture:capture  ){ additional pattern matching functions }
   - note: Matches minimum n and maximum m characters.
         Begins by matching n characters. Then, for eager evaluation, it matches
         up to the mth character (backing off when backtracking occurs).
   */
   
   public final func nTomWordChar_peek
   (
      n              : Int,
      m              : Int,
      capture        : RefSubstring,
      _ tail         : PatClosure = { true }
   )->Bool
   {
      let saveStart = cursor
      let saveEnd   = endStr

      // API sanity
      
      assert(n >= 0 && m >= 0, "nTomWordChar_peek(capture:) requires non-negative bounds")
      assert(n <= m,           "nTomWordChar_peek(capture:) requires n ≤ m")

      // ---- Peek scan: ensure at least n word chars, then greedily up to m ----
      
      var i     = cursor
      var count = 0

      // Meet minimum n
      
      while count < n
      {
         guard i < endStr, isWordChar(haystack[i]) else
         {
            return restoreIndexes(false, saveStart, saveEnd)
         }
         i = haystack.index( after: i )
         count &+= 1
      }

      // Greedy up to m (still peeking; do not advance real cursor)
      
      while count < m, i < endStr, isWordChar(haystack[i])
      {
         i = haystack.index( after: i )
         count &+= 1
      }

      // ---- Peek semantics: do not consume; just run tail ----
      
      capture.s = haystack[saveStart..<i]
      let ok = tailGate(tail)
      return restoreIndexes(ok, saveStart, saveEnd)
   }
   
   //-------------------------------------------------------------------------
   
   /**
   zeroOrOneWordChar(\_: )->Bool --
   Matches an optional character that would belong to a word (letters, numbers, underscores).
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrOneWordChar( ){ additional pattern matching functions }
   */
   
   @inline(__always)
   public final func zeroOrOneWordChar
   (
      _ tail : PatClosure = { true }
   )->Bool
   {
      // Match 0 or 1 word character by delegating to nTomWordChar
      return nTomWordChar(n: 0, m: 1, tail)
   }

   /**
   zeroOrOneWordChar(capture:\_: )->Bool --
   Matches an optional character that would belong to a word (letters, numbers, underscores).
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrOneWordChar( capture:capture: ){ additional pattern matching functions }
   */
   
   @inline(__always)
   public final func zeroOrOneWordChar
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   )->Bool
   {
      // Match 0 or 1 word character by delegating to nTomWordChar
      
      return nTomWordChar(n: 0, m: 1, capture:capture, tail)
   }

   /**
   zeroOrOneWordChar_lazy(\_: )->Bool --
   Matches an optional character that would belong to a word (letters, numbers, underscores).
   Lazy matching.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrOneWordChar_lazy( ){ additional pattern matching functions }
   */
   
   @inline(__always)
   public final func zeroOrOneWordChar_lazy
   (
      _ tail : PatClosure = { true }
   )->Bool
   {
      // Lazy: prefer matching zero; only take one word char if the tail needs it.
      
      return nTomWordChar_lazy(n: 0, m: 1, tail)
   }


   /**
   zeroOrOneWordChar_lazy(capture:\_: )->Bool --
   Matches an optional character that would belong to a word (letters, numbers, underscores).
   Lazy matching, capturing version.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrOneWordChar_lazy( capture:capture: ){ additional pattern matching functions }
   */
   
   @inline(__always)
   public final func zeroOrOneWordChar_lazy
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   )->Bool
   {
      // Match 0 or 1 word character by delegating to nTomWordChar
      
      return nTomWordChar_lazy(n: 0, m: 1, capture:capture, tail)
   }


   /**
   zeroOrOneWordChar_peek(\_: )->Bool --
   Matches an optional character that would belong to a word (letters, numbers, underscores).
   Does not consume matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrOneWordChar_peek(){ additional pattern matching functions }
   */

   @inline(__always)
   public final func zeroOrOneWordChar_peek
   (
      _ tail : PatClosure = { true }
   )->Bool
   {
      // Peek: verify 0 or 1 word character without consuming input.
      return nTomWordChar_peek(n: 0, m: 1, tail)
   }

   /**
   zeroOrOneWordChar_peek(capture:\_: )->Bool --
   Matches an optional character that would belong to a word (letters, numbers, underscores).
   Does not consume matched text, capturing version.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrOneWordChar_peek( capture:capture: ){ additional pattern matching functions }
   */
   
   @inline(__always)
   public final func zeroOrOneWordChar_peek
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   )->Bool
   {
      // Peek: capture 0 or 1 word character without consuming input.
      
      return nTomWordChar_peek(n: 0, m: 1, capture:capture, tail)
   }

   /**
   zeroOrMoreWordChar(\_: )->Bool --
   Matches an optional character that would belong to a word (letters, numbers, underscores).
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrMoreWordChar( ){ additional pattern matching functions }
   */
   
   @inline(__always)
   public final func zeroOrMoreWordChar
   (
      _ tail : PatClosure = { true }
   )->Bool
   {
      // Match 0..∞ word characters by delegating to nTomWordChar
      
      return nTomWordChar(n: 0, m: .max, tail)
   }

   /**
   zeroOrMoreWordChar(capture:\_: )->Bool --
   Matches an optional character that would belong to a word (letters, numbers, underscores).
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrMoreWordChar( capture:capture: ){ additional pattern matching functions }
   */
   
   @inline(__always)
   public final func zeroOrMoreWordChar
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   )->Bool
   {
      // Match 0..∞ word characters (capturing) via nTomWordChar
      return nTomWordChar(n: 0, m: .max, capture:capture, tail)
   }

   /**
   zeroOrMoreWordChar_lazy(\_: )->Bool --
   Matches an optional character that would belong to a word (letters, numbers, underscores).
   Lazy matching.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrMoreWordChar_lazy( ){ additional pattern matching functions }
   */
   
   @inline(__always)
   public final func zeroOrMoreWordChar_lazy
   (
      _ tail : PatClosure = { true }
   )->Bool
   {
      // Lazy: prefer zero; only consume as many as tail requires
      return nTomWordChar_lazy(n: 0, m: .max, tail)
   }

   /**
   zeroOrMoreWordChar_lazy(capture:\_: )->Bool --
   Matches zero or more characters that would belong to a word (letters, numbers, underscores).
   Lazy matching, capturing version.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrMoreWordChar_lazy( capture:capture: ){ additional pattern matching functions }
   */
   
   @inline(__always)
   public final func zeroOrMoreWordChar_lazy
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   )->Bool
   {
      // Lazy + capture: prefer zero; capture the minimal span that lets tail succeed
      return nTomWordChar_lazy(n: 0, m: .max, capture:capture, tail)
   }

   /**
   zeroOrMoreWordChar_peek(\_: )->Bool --
   Matches zero or more characters that would belong to a word (letters, numbers, underscores).
   Does not consume matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrMoreWordChar_peek(){ additional pattern matching functions }
   */

   @inline(__always)
   public final func zeroOrMoreWordChar_peek
   (
      _ tail : PatClosure = { true }
   )->Bool
   {
      // Peek: verify (without consuming) that 0..∞ word characters are available
      return nTomWordChar_peek(n: 0, m: .max, tail)
   }

   /**
   zeroOrMoreWordChar_peek(capture:\_: )->Bool --
   Matches zero or more characters that would belong to a word (letters, numbers, underscores).
   Does not consume matched text, capturing version.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrMoreWordChar_peek( capture:capture: ){ additional pattern matching functions }
   */
   
   @inline(__always)
   public final func zeroOrMoreWordChar_peek
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   )->Bool
   {
      // Peek + capture: capture the maximal 0..∞ span without consuming
      
      return nTomWordChar_peek(n: 0, m: .max, capture:capture, tail)
   }


   /**
   oneOrMoreWordChar(\_: )->Bool --
   Matches one or more character thats would belong to a word (letters, numbers, underscores).
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  oneOrMoreWord( ){ additional pattern matching functions }
   */
   
   @inline( __always )
   public final func oneOrMoreWordChar
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomWordChar(
            n  :1,
            m  :Int.max,
            tail
         )
  } // end oneWord
   
   /**
   oneOrMoreWordChar_lazy(\_: )->Bool --
   Matches one or more character thats would belong to a word (letters, numbers, underscores).
   Lazy matching.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  oneOrMoreWord_lazy( ){ additional pattern matching functions }
   */
   
   @inline( __always )
   public final func oneOrMoreWordChar_lazy
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomWordChar_lazy(
            n  :1,
            m  :Int.max,
            tail
         )
  } // end oneOrMoreWordChar_lazy

   
   /**
   oneOrMoreWordChar_peek(\_: )->Bool --
   Matches one or more character thats would belong to a word (letters, numbers, underscores).
   Does not consume matched text.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  oneOrMoreWordChar_peek(  ){ additional pattern matching functions }
   */
   
   @inline( __always )
   public final func oneOrMoreWordChar_peek
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomWordChar_peek(
            n  :1,
            m  :Int.max,
            tail
         )
  } // end oneOrMoreWordChar_peek

   /**
   oneOrMoreWordChar( capture:\_: )->Bool --
   Matches one or more character thats would belong to a word (letters, numbers, underscores).
   Captures matched text.
   
   - parameter capture:Substring; Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  oneOrMoreWord( capture:capture ){ additional pattern matching functions }
   */
   
   @inline( __always )
   public final func oneOrMoreWordChar
   (
      capture	      :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            let end = cursor
            
            capture.s =  haystack[ saveStart..<end]
            return tailGate( tail )
         }
         
      return
         nTomWordChar( n:1, m:Int.max, tail2 )

  } // end oneOrMoreWordChar
   
   /**
   oneOrMoreWordChar_peek(\_: )->Bool --
   Matches one or more character thats would belong to a word (letters, numbers, underscores).
   Does not consume matched text.
   
   - parameter capture:Substring; (overloaded version) Places matched string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  oneOrMoreWordChar_peek(  ){ additional pattern matching functions }
   */
   
   @inline( __always )
   public final func oneOrMoreWordChar_peek
   (
      capture	      :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      
         // Helper, to capture text:
   
         func tail2()->Bool
         {
            capture.s =  haystack[ saveStart..<cursor]
            cursor      = saveStart
            return tailGate( tail )
         }
         
      return
         nTomWordChar( n:1, m:Int.max, tail2 )

  } // end oneOrMoreWordChar_peek
  
   /**
   nWordChar( n:_, _:_ )->Bool --
   Matches exactly «n» characters that would belong to a word (letters, numbers, underscores).

   - parameter n:Int; Exact number of word characters to match.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if exactly «n» word chars match and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nWordChar( n: 3 ){ additional pattern-matching functions }
   */
   @inline(__always)
   public final func nWordChar
   (
      n      : Int,
      _ tail : PatClosure = { true }
   )->Bool
   {
      // Match exactly n word characters (non-capturing)
      
      return nTomWordChar(n: n, m: n, tail)
   }

   /**
   nWordChar( n:_, capture:_, _:_ )->Bool --
   Matches exactly «n» characters that would belong to a word (letters, numbers, underscores).
   Captures the matched substring.

   - parameter n:Int; Exact number of word characters to match.
   - parameter capture:Substring; Places matched string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if exactly «n» word chars match and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nWordChar( n: 3, capture:&s ){ ... }
   */
   @inline(__always)
   public final func nWordChar
   (
      n        : Int,
      capture  : RefSubstring,
      _ tail   : PatClosure = { true }
   )->Bool
   {
      // Match exactly n word characters (capturing)
      
      return nTomWordChar(n: n, m: n, capture:capture, tail)
   }


   /**
   nWordChar_peek( n:_, _:_ )->Bool --
   Checks (without consuming) that exactly «n» upcoming characters are word characters
   (letters, numbers, underscores). Does not consume matched text.

   - parameter n:Int; Exact number of word characters to verify.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if exactly «n» word chars are present and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nWordChar_peek( n: 3 ){ additional pattern-matching functions }
   */
   @inline(__always)
   public final func nWordChar_peek
   (
      n      : Int,
      _ tail : PatClosure = { true }
   )->Bool
   {
      // Peek: verify exactly n without consuming
      return nTomWordChar_peek(n: n, m: n, tail)
   }

   /**
   nWordChar_peek( n:_, capture:_, _:_ )->Bool --
   Checks (without consuming) that exactly «n» upcoming characters are word characters
   (letters, numbers, underscores), and captures that span. Does not consume matched text.

   - parameter n:Int; Exact number of word characters to verify.
   - parameter capture:Substring; Places matched (peeked) string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if exactly «n» word chars are present and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nWordChar_peek( n: 2, capture:&s ){ ... }
   */
   @inline(__always)
   public final func nWordChar_peek
   (
      n        : Int,
      capture  : RefSubstring,
      _ tail   : PatClosure = { true }
   )->Bool
   {
      // Peek + capture: capture exactly n without consuming
      return nTomWordChar_peek(n: n, m: n, capture:capture, tail)
   }
     
     
   /**
   upToWordChar(\_: )->Bool --
   Matches all text up to, but not including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  upToWordChar(  ){ additional pattern matching functions }
   */
   
   public final func upToWordChar
   (
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = isWordChar( haystack[ cursor ] )
         if result {break}
         incCursor()
      }

      // Try matching the rest of the string:
      
      if result && tailGate( tail ) { return true }

      // Failed, so restore cursor:
      
      cursor = saveStart
      return false
   } // end uptoWordChar
   
   /**
   upToWordChar(capture:\_: )->Bool --
   Matches all text up to, but not including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  upToWordChar( capture:rs ){ additional pattern matching functions }
   */
   
   public final func upToWordChar
   (
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = isWordChar( haystack[ cursor ] )
         if result {break}
         incCursor()
      }
      
      // Try matching the rest of the string:
      
      if result
      {
         capture.s = haystack[ saveStart..<cursor ]
         if tailGate( tail ) { return true }
      }
      
      // Failed, so restore cursor:
      
      cursor = saveStart
      return false
   } // end uptoWordChar (capturing version)
   
   /**
   upToWordChar_peek(\_: )->Bool --
   Matches all text up to, but not including, a single character that would belong to a word (letters, numbers, underscores).
   Does not consume matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  upToWordChar_peek(  ){ additional pattern matching functions }
   */
   
   public final func upToWordChar_peek
   (
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = isWordChar( haystack[ cursor ] )
         if result {break}
         incCursor()
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      
      cursor = saveStart
      if result
      {
         return tailGate( tail )
      }
      return false
      
   } // end uptoWordChar_peek
   
   /**
   upToWordChar_peek(capture:\_: )->Bool --
   Matches all text up to, but not including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  upToWordChar_peek( capture:rs ){ additional pattern matching functions }
   */
   
   public final func upToWordChar_peek
   (
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = isWordChar( haystack[ cursor ] )
         if result {break}
         incCursor()
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      
      if result
      {
         capture.s = haystack[ saveStart..<cursor]
         cursor = saveStart
         return tailGate( tail )
      }
      cursor = saveStart // Restore on failure
      return false
    } // end uptoWordChar (capturing version)
   
   /**
   thruWordChar(\_: )->Bool --
   Matches all text up to, and including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruWordChar(  ){ additional pattern matching functions }
   */
   
   public final func thruWordChar
   (
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = isWordChar( haystack[ cursor ] )
         incCursor()
         if result {break}
      }
      
      // Try matching the rest of the string:
      
      if result && tailGate( tail ) { return true }

      // Failed, so restore cursor:
      
      cursor = saveStart
      return false
   } // end thruWordChar
   
   /**
   thruWordChar(capture:\_: )->Bool --
   Matches all text up to, and including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruWordChar( capture:rs ){ additional pattern matching functions }
   */
   
   public final func thruWordChar
   (
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = isWordChar( haystack[ cursor ] )
         incCursor()
         if result {break}
      }
      
      // Try matching the rest of the string:
      
      if result
      {
         capture.s = haystack[ saveStart..<cursor ]
         if tailGate( tail ) { return true }
      }
      
      // Failed, so restore cursor:
      
      cursor = saveStart
      return false
   } // end thruWordChar (capturing version)
   
   /**
   thruWordChar_peek(\_: )->Bool --
   Matches all text up to, and including, a single character that would belong to a word (letters, numbers, underscores).
   Does not consume matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruWordChar_peek(  ){ additional pattern matching functions }
   */
   
   public final func thruWordChar_peek
   (
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = isWordChar( haystack[ cursor ] )
         incCursor()
         if result {break}
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      
      cursor = saveStart
      if result
      {
         return tailGate( tail )
      }
      return false
      
   } // end thruWordChar_peek
   
   /**
   thruWordChar_peek(capture:\_: )->Bool --
   Matches all text up to, and including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruWordChar_peek( capture:rs ){ additional pattern matching functions }
   */
   
   public final func thruWordChar_peek
   (
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = isWordChar( haystack[ cursor ] )
         incCursor()
         if result {break}
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      
      if result
      {
         capture.s = haystack[ saveStart..<cursor]
         cursor = saveStart
         return tailGate( tail )
      }
      cursor = saveStart // Restore on failure
      return false
    } // end thruWordChar_peek (capturing version)
   
   
   /**
   upToNotWordChar(\_: )->Bool --
   Matches all text up to, but not including, a single character that is not a word character..
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  upToNotWordChar(  ){ additional pattern matching functions }
   */
   
   public final func upToNotWordChar
   (
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = !isWordChar( haystack[ cursor ] )
         if result {break}
         incCursor()
      }
      
      // Try matching the rest of the string:
      
      if result && tailGate( tail ) { return true }

      // Failed, so restore cursor:
      
      cursor = saveStart
      return false
   } // end uptoWordChar
   
   /**
   upToNotWordChar(capture:\_: )->Bool --
   Matches all text up to the first non-word character.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  upToNotWordChar( capture:rs ){ additional pattern matching functions }
   */
   
   public final func upToNotWordChar
   (
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = !isWordChar( haystack[ cursor ] )
         if result {break}
         incCursor()
      }
      
      // Try matching the rest of the string:
      
      if result
      {
         capture.s = haystack[ saveStart..<cursor ]
         if tailGate( tail ) { return true }
      }
      
      // Failed, so restore cursor:
      
      cursor = saveStart
      return false
   } // end upToNotWordChar (capturing version)
   
   /**
   upToNotWordChar_peek(\_: )->Bool --
   Matches all text to first non-word character; Does not consume matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  upToNotWordChar_peek(  ){ additional pattern matching functions }
   */
   
   public final func upToNotWordChar_peek
   (
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = !isWordChar( haystack[ cursor ] )
         if result {break}
         incCursor()
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      
      cursor = saveStart
      if result
      {
         return tailGate( tail )
      }
      return false
      
   } // end upToNotWordChar_peek
   
   /**
   upToNotWordChar_peek(capture:\_: )->Bool --
   Matches all text to first non-word character; Does not consume matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  upToWordChar_peek( capture:rs ){ additional pattern matching functions }
   */
   
   public final func upToNotWordChar_peek
   (
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = !isWordChar( haystack[ cursor ] )
         if result {break}
         incCursor()
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      
      if result
      {
         capture.s = haystack[ saveStart..<cursor]
         cursor = saveStart
         return tailGate( tail )
      }
      cursor = saveStart // Restore on failure
      return false
    } // end upToNotWordChar_peek (capturing version)
   
   /**
   thruNotWordChar(\_: )->Bool --
   Matches all text up to, and including, first non-word character.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruNotWordChar(  ){ additional pattern matching functions }
   */
   
   public final func thruNotWordChar
   (
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = !isWordChar( haystack[ cursor ] )
         incCursor()
         if result {break}
      }
      
      // Try matching the rest of the string:
      
      if result && tailGate( tail ) { return true }

      // Failed, so restore cursor:
      
      cursor = saveStart
      return false
   } // end thruNotWordChar
   
   /**
   thruNotWordChar(capture:\_: )->Bool --
   Matches all text up to, and including, first non-word character.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruNotWordChar( capture:rs ){ additional pattern matching functions }
   */
   
   public final func thruNotWordChar
   (
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = !isWordChar( haystack[ cursor ] )
         incCursor()
         if result {break}
      }
      
      // Try matching the rest of the string:
      
      if result
      {
         capture.s = haystack[ saveStart..<cursor ]
         if tailGate( tail ) { return true }
      }
      
      // Failed, so restore cursor:
      
      cursor = saveStart
      return false
   } // end thruNotWordChar (capturing version)
   
   /**
   thruNotWordChar_peek(\_: )->Bool --
   Matches all text up to, and including, first non-word character.
   Does not consume matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruNotWordChar_peek(  ){ additional pattern matching functions }
   */
   
   public final func thruNotWordChar_peek
   (
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = !isWordChar( haystack[ cursor ] )
         incCursor()
         if result {break}
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      
      cursor = saveStart
      if result
      {
         return tailGate( tail )
      }
      return false
      
   } // end thruNotWordChar_peek
   
   /**
   thruNotWordChar_peek(capture:\_: )->Bool --
   Matches all text up to, and including, first non-word character.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruNotWordChar_peek( capture:rs ){ additional pattern matching functions }
   */
   
   public final func thruNotWordChar_peek
   (
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      var result     = true
      
      while cursor < endStr
      {
         result = !isWordChar( haystack[ cursor ] )
         incCursor()
         if result {break}
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      
      if result
      {
         capture.s = haystack[ saveStart..<cursor]
         cursor = saveStart
         return tailGate( tail )
      }
      cursor = saveStart // Restore on failure
      return false
    } // end thruNotWordChar_peek (capturing version)
   

   //=========================================================================
   
   // MARK: - Word boundary anchors with ASCII fast path (non-consuming)

   // =======================================================
   // Private helpers
   // =======================================================

   @inline(__always)
   private func __isASCIIWordByte(_ b: UInt8) -> Bool
   {
      // '0'..'9'
      if b >= 48 && b <= 57 { return true }
      // 'A'..'Z' or 'a'..'z' via fold bit 0x20
      let folded = b | 0x20
      if folded >= 97 && folded <= 122 { return true }
      // '_'
      return b == 95
   }

   @inline(__always)
   private func __isWordChar(_ ch: Character) -> Bool
   {
      // Unicode-aware definition consistent with the rest of SPML:
      // letters, numbers, underscore
      return ch.isLetter || ch.isNumber || ch == "_"
   }

   /**
    Returns (leftIsWord, rightIsWord, usedFast).
    If both sides are ASCII (or BOS/EOS), `usedFast` is true and the Booleans
    are computed from raw UTF-8 bytes. Otherwise, `usedFast` is false and the
    caller should treat the returned Booleans as Unicode-aware (already computed).
    */
   @inline(__always)
   private func __wordBoundarySidesFast() -> (Bool, Bool, Bool)
   {
      var usedFast = true

      // LEFT side (prev char) — treat BOS as non-word
      var leftIsWord = false
      if cursor > haystack.startIndex
      {
         let iPrev = haystack.index(before: cursor)
         let bPrev = haystack.utf8[iPrev]
         if bPrev < 0x80
         {
            leftIsWord = __isASCIIWordByte(bPrev)
         }
         else
         {
            usedFast = false
            leftIsWord = __isWordChar(haystack[iPrev])
         }
      }
      else
      {
         leftIsWord = false
      }

      // RIGHT side (current char) — treat EOS as non-word
      
      var rightIsWord = false
      if cursor < endStr
      {
         let bNext = haystack.utf8[cursor]
         if bNext < 0x80
         {
            rightIsWord = __isASCIIWordByte(bNext)
         }
         else
         {
            usedFast = false
            rightIsWord = __isWordChar(haystack[cursor])
         }
      }
      else
      {
         rightIsWord = false
      }

      return (leftIsWord, rightIsWord, usedFast)
   }

   //--------------------------------------------------------------------------
   
   /**
    wordBoundary(_:) -> Bool --
    Non-consuming **word boundary** test (like `\b`).
    Succeeds if the character **before** the cursor and the character **at** the
    cursor have **different** “word-ness” (word vs non-word), counting BOS/EOS.

    Fast path: If both sides are ASCII, the helper uses a direct UTF-8 byte check
    (`[A-Za-z0-9_]`). Otherwise it falls back to a Unicode-aware check using
    `Character.isLetter || .isNumber || '_'`.

    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(1).
    - Usage:  wordBoundary { s("cat") { wordBoundary { true } } }  // \bcat\b
    - note: The function is **non-consuming**; the input position is not changed.
    */
    
   @inline(__always)
   public final func wordBoundary(
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let (leftIsWord, rightIsWord, _) = __wordBoundarySidesFast()
      if leftIsWord != rightIsWord
      {
         return tailGate(tail)
      }
      return false
   }

   /**
    notWordBoundary(_:) -> Bool --
    Non-consuming **non-word boundary** test (like `\B`).
    Succeeds if the character **before** and **at** the cursor have the **same**
    “word-ness” (both word or both non-word), counting BOS/EOS.

    Fast path: If both sides are ASCII, the helper uses a direct UTF-8 byte check
    (`[A-Za-z0-9_]`). Otherwise it falls back to a Unicode-aware check using
    `Character.isLetter || .isNumber || '_'`.

    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(1).
    - Usage:  notWordBoundary { c("_") { true } }  // refuse boundaries
    - note: The function is **non-consuming**; the input position is not changed.
    */
    
   @inline(__always)
   public final func notWordBoundary(
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let (leftIsWord, rightIsWord, _) = __wordBoundarySidesFast()
      if leftIsWord == rightIsWord
      {
         return tailGate(tail)
      }
      return false
   }



  
   //------------------------------------------------------------------------
   //
   // Special ASCII digit character set tests:
   
   /**
   aDigit(\_: )->Bool --
   Matches a single ASCII decimal digit.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  aDigit(  ){ additional pattern matching functions }
   */
   
   public final func aDigit
   (
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let ch = haystack[cursor]
      if ch >= "0" && ch <= "9"
      {
         incCursor()
         return tailGate( tail )
      }
      return false
      
   } // end aDigit


   /**
   nADigit(n:\_: )->Bool --
   Matches exactly n ASCII decimal digits.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nADigit( n:n  ){ additional pattern matching functions }
   */

   public final func nADigit
   (
       n      : Int,
       _ tail : PatClosure = { true }
   ) -> Bool
   {
       let save = cursor
       var i    = cursor

       // Fast ASCII scan: check exactly n bytes for '0'...'9'
       
       var k = 0
       while k < n
       {
           if i >= endStr
           {
               cursor = save
               return false
           }

           let b = haystack.utf8[i]
           if b < 48 || b > 57       // '0' (48) ... '9' (57)
           {
               cursor = save
               return false
           }

           haystack.utf8.formIndex(after: &i)
           k &+= 1
       }

       // Matched n digits; commit the cursor and run the continuation
       
       cursor = i
       if tailGate(tail)
       {
           return true
       }

       cursor = save
       return false
   }
 
   /**
   nADigit(n:capture:\_: )->Bool --
   Matches exactly n ASCII decimal digits.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nADigit( n:n, capture:capture  ){ additional pattern matching functions }
   */

   public final func nADigit
   (
      n       : Int,
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      let saveStart = cursor
      
      @inline(__always)
      func tail2() -> Bool
      {
         // Capture the matched span *before* running the tail
         
         capture.s = haystack[saveStart..<cursor]
         return tailGate( tail )
      }

      return nADigit( n:n, tail2 )
   }


   /**
   nTomADigit(n:m:\_: )->Bool --
   Matches n to m ASCII decimal digits.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nTomADigit( n:n, m:m  ){ additional pattern matching functions }
   */
 
   public final func nTomADigit
   (
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Programmer errors
      
      assert(n >= 0 && m >= 0, "nTomDigit requires non-negative bounds")
      assert(n <= m,           "nTomDigit requires n ≤ m")

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // ---- Phase 1: satisfy the minimum n ----
      
      while cnt < n
      {
         if i >= endStr { cursor = save; return false }
         let b = haystack.utf8[i]
         if b < 48 || b > 57 { cursor = save; return false } // not '0'...'9'
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Phase 2: greedily extend up to m ----
      
      while cnt < m
      {
         if i >= endStr { break }
         let b = haystack.utf8[i]
         if b < 48 || b > 57 { break }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Phase 3: tail + backtrack down to the fence (n) ----
      
      while true
      {
         cursor = i
         if tailGate(tail) { return true }

         // If at the fence, fail and restore
         
         if cnt == n
         {
            cursor = save
            return false
         }

         // Step back one digit (ASCII => 1 byte)
         
         haystack.utf8.formIndex(before: &i)
         cnt &-= 1
      }
   }


   /**
   nTomADigit_lazy(n:m:\_: )->Bool --
   Matches n to m ASCII decimal digits.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nTomADigit_lazy( n:n, m:m  ){ additional pattern matching functions }
   */
 
   public final func nTomADigit_lazy
   (
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Programmer errors
      assert(n >= 0 && m >= 0, "nTomADigit_lazy requires non-negative bounds")
      assert(n <= m,           "nTomADigit_lazy requires n ≤ m")

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // ---- Phase 1: satisfy the minimum n (ASCII '0'...'9') ----
      
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if b < 48 || b > 57  // not a digit
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Phase 2 (lazy): try tail first; only consume more if tail fails ----
      
      while true
      {
         cursor = i
         if tailGate(tail) { return true }

         // Tail failed; if we've reached m, or next isn't a digit, fail
         if cnt == m
         {
            cursor = save
            return false
         }
         if i >= endStr
         {
            cursor = save
            return false
         }

         let b = haystack.utf8[i]
         if b < 48 || b > 57
         {
            cursor = save
            return false
         }

         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }
   }
   
   /**
   nTomADigit_peek(n:m:\_: )->Bool --
   Matches n to m ASCII decimal digits. Does not consume matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nTomADigit_peek( n:n, m:m  ){ additional pattern matching functions }
   */

   public final func nTomADigit_peek
   (
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Programmer errors
      
      assert(n >= 0 && m >= 0, "nTomADigit_peek requires non-negative bounds")
      assert(n <= m,           "nTomADigit_peek requires n ≤ m")

      let save = cursor
      var i    = cursor

      // Peek-only: just ensure at least n ASCII digits ('0'...'9') exist.
      
      var k = 0
      while k < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if b < 48 || b > 57       // not a digit
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         k &+= 1
      }

      // Peek semantics: do not consume; run tail at original position.
      
      cursor = save
      return tailGate(tail)
   }


   /**
   nTomADigit(n:m:capture:\_: )->Bool --
   Matches n to m ASCII decimal digits and captures matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nTomADigit( n:n, m:m, capture:capture  ){ additional pattern matching functions }
   */
 
   public final func nTomADigit
   (
      n       : Int,
      m       : Int,
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      // Bounds sanity
      assert(n >= 0 && m >= 0, "nTomDigit(capture:) requires non-negative bounds")
      assert(n <= m,           "nTomDigit(capture:) requires n ≤ m")

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // ---- Phase 1: satisfy the minimum n (ASCII '0'...'9') ----
      
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if b < 48 || b > 57  // not a digit
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Phase 2: greedily extend up to m ----
      
      while cnt < m
      {
         if i >= endStr { break }
         let b = haystack.utf8[i]
         if b < 48 || b > 57 { break }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Phase 3: tail + backtrack down to the fence (n) ----
      
      while true
      {
         // Commit current match length, run tail
         
         cursor = i
         capture.s = haystack[save..<cursor]
         if tailGate(tail) {return true}

         // Need to backtrack? stop at fence n
         
         if cnt == n
         {
            cursor = save
            return false
         }

         // Back up one ASCII digit (1 byte)
         
         haystack.utf8.formIndex(before: &i)
         cnt &-= 1
      }
   }


   /**
   nTomADigit_lazy(n:m:capture:\_: )->Bool --
   Matches n to m ASCII decimal digits and captures matched text. Lazy matching.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nTomADigit_lazy( n:n, m:m, capture:capture  ){ additional pattern matching functions }
   */
 
   public final func nTomADigit_lazy
   (
      n       : Int,
      m       : Int,
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      // Bounds sanity
      
      assert(n >= 0 && m >= 0, "nTomDigit_lazy(capture:) requires non-negative bounds")
      assert(n <= m,           "nTomDigit_lazy(capture:) requires n ≤ m")

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // ---- Phase 1: satisfy the minimum n (ASCII '0'...'9') ----
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if b < 48 || b > 57 // not a digit
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Phase 2 (lazy): try tail first; only consume more if tail fails ----
      
      while true
      {
         cursor = i
         capture.s = haystack[save..<cursor]
         if tailGate(tail){return true}

         // Tail failed; if we've reached m, or next isn't a digit, fail
         
         if cnt == m
         {
            cursor = save
            return false
         }
         if i >= endStr
         {
            cursor = save
            return false
         }

         let b = haystack.utf8[i]
         if b < 48 || b > 57
         {
            cursor = save
            return false
         }

         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }
   }

   /**
   nTomADigit_peek(n:m:capture:\_: )->Bool --
   Matches n to m ASCII decimal digits and captures matched text. Lazy matching.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nTomADigit_peek( n:n, m:m, capture:capture  ){ additional pattern matching functions }
   */
 
   public final func nTomADigit_peek
   (
      n       : Int,
      m       : Int,
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      // Bounds sanity
      
      assert(n >= 0 && m >= 0, "nTomADigit_peek(capture:) requires non-negative bounds")
      assert(n <= m,           "nTomADigit_peek(capture:) requires n ≤ m")

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // ---- Peek Phase 1: ensure at least n ASCII digits ('0'...'9') ----
      
      while cnt < n
      {
         if i >= endStr { cursor = save; return false }
         let b = haystack.utf8[i]
         if b < 48 || b > 57 { cursor = save; return false } // not a digit
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Peek Phase 2: (optional) extend up to m for capture span ----
      
      while cnt < m
      {
         if i >= endStr { break }
         let b = haystack.utf8[i]
         if b < 48 || b > 57 { break }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Peek semantics: do not consume; run tail at original cursor ----
      
      cursor = save
      capture.s = haystack[save..<i]
      return tailGate(tail)
   }


   /**
   zeroOrOneADigit(\_: )->Bool --
   Matches an optional ASCII decimal digit.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrOneADigit( n:n, m:m, capture:capture  ){ additional pattern matching functions }
   */
 
   @inline(__always)
   public final func zeroOrOneADigit
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Match 0 or 1 ASCII digit by delegating to nTomADigit
      return nTomADigit(n: 0, m: 1, tail)
   }
   
   /**
   zeroOrOneADigit(capture:\_: )->Bool --
   Matches an optional ASCII decimal digit.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrOneADigit( n:n, m:m, capture:capture  ){ additional pattern matching functions }
   */
 
   @inline(__always)
   public final func zeroOrOneADigit
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      // Match 0 or 1 ASCII digit by delegating to nTomADigit
      
      return nTomADigit(n: 0, m: 1, capture:capture, tail)
   }


   /**
   zeroOrMoreADigit(\_: )->Bool --
   Matches zero or more ASCII decimal digits.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrMoreADigit( n:n, m:m  ){ additional pattern matching functions }
   */
 
   @inline(__always)
   public final func zeroOrMoreADigit
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Match 0..∞ ASCII digits by delegating to nTomADigit
      
      return nTomADigit(n: 0, m: Int.max, tail)
   }
   
   /**
   zeroOrMoreADigit(capture:\_: )->Bool --
   Matches zero or more ASCII decimal digits.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrMoreADigit( n:n, m:m, capture:capture  ){ additional pattern matching functions }
   */
 
   @inline(__always)
   public final func zeroOrMoreADigit
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      // Match 0..∞ ASCII digits by delegating to nTomADigit
      
      return nTomADigit(n: 0, m: Int.max, capture:capture, tail)
   }


   /**
   oneOrMoreADigit(\_: )->Bool --
   Matches one or more ASCII decimal digits.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  oneOrMoreADigit( n:n, m:m ){ additional pattern matching functions }
   */
 
   @inline(__always)
   public final func oneOrMoreADigit
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Match 1..∞ ASCII digits by delegating to nTomADigit
      
      return nTomADigit(n: 1, m: Int.max, tail)
   }

   /**
   oneOrMoreADigit(capture:\_: )->Bool --
   Matches zero or more ASCII decimal digits.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  oneOrMoreADigit( n:n, m:m, capture:capture  ){ additional pattern matching functions }
   */
 
   @inline(__always)
   public final func oneOrMoreADigit
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      // Match 1..∞ ASCII digits by delegating to nTomADigit
      
      return nTomADigit(n: 1, m: Int.max, capture:capture, tail)
   }


   //--------------------------------------------------------------------------
   
   /**
   uptoADigit(\_: )->Bool --
   Matches all text up to, but not including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  uptoADigit(  ){ additional pattern matching functions }
   */
   
   public final func uptoADigit
   (
      _ tail :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            ascii >= 48 && ascii <= 57   // '0' (48) ... '9' (57)
         {
            result = true
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string:
      if result && tailGate( tail )
      {
         return true
      }

      // Failed, so restore cursor:
      cursor = saveStart
      return false
   } // end upToADigit
   
   /**
   uptoADigit(capture:\_: )->Bool --
   Matches all text up to, but not including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  uptoADigit( capture:rs ){ additional pattern matching functions }
   */
   
   public final func uptoADigit
   (
      capture :RefSubstring,
      _ tail  :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            ascii >= 48 && ascii <= 57   // '0' (48) ... '9' (57)
         {
            result = true
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string:
      if result
      {
         capture.s = haystack[saveStart..<cursor]
         cursor    = saveStart
         if tailGate( tail )
         {
            return true
         }
      }
      
      // Failed, so restore cursor:
      cursor = saveStart
      return false
   } // end upToADigit (capturing version)
   
   /**
   uptoADigit_peek(\_: )->Bool --
   Matches all text up to, but not including, a single character that would belong to a word (letters, numbers, underscores).
   Does not consume matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  uptoADigit_peek(  ){ additional pattern matching functions }
   */
   
   public final func uptoADigit_peek
   (
      _ tail :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            ascii >= 48 && ascii <= 57   // '0' (48) ... '9' (57)
         {
            result = true
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      cursor = saveStart
      
      if result
      {
         return tailGate( tail )
      }
      return false
      
   } // end uptoADigit_peek

   
   /**
   uptoADigit_peek(capture:\_: )->Bool --
   Matches all text up to, but not including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  uptoADigit_peek( capture:rs ){ additional pattern matching functions }
   */
   
   public final func uptoADigit_peek
   (
      capture :RefSubstring,
      _ tail  :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            ascii >= 48 && ascii <= 57   // '0' (48) ... '9' (57)
         {
            result = true
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      if result
      {
         capture.s = haystack[saveStart..<cursor]
         cursor    = saveStart
         return tailGate( tail )
      }
      
      cursor = saveStart // Restore on failure
      return false
   } // end uptoADigit_peek (capturing version)
   
   /**
   thruADigit(\_: )->Bool --
   Matches all text up to, and including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruADigit(  ){ additional pattern matching functions }
   */
   
   public final func thruADigit
   (
      _ tail :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
      // Fail on empty string:
      
      guard cursor < endStr else {return false}
      
      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            ascii >= 48 && ascii <= 57   // '0' (48) ... '9' (57)
         {
            result = true
            incCursor()
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string:
      
      if result && tailGate( tail )
      {
         return true
      }

      // Failed, so restore cursor:
      
      cursor = saveStart
      return false
   } // end thruADigit
      
   /**
   thruADigit(capture:\_: )->Bool --
   Matches all text up to, and including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruADigit( capture:rs ){ additional pattern matching functions }
   */
   
   public final func thruADigit
   (
      capture :RefSubstring,
      _ tail  :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
      // Fail on empty string:
      
      guard cursor < endStr else {return false}

      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            ascii >= 48 && ascii <= 57   // '0' (48) ... '9' (57)
         {
            result = true
            incCursor()
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string:
      if result
      {
         capture.s = haystack[saveStart..<cursor]
         cursor    = saveStart
         if tailGate( tail )
         {
            return true
         }
      }
      
      // Failed, so restore cursor:
      cursor = saveStart
      return false
   } // end thruADigit (capturing version)
   
   /**
   thruADigit_peek(\_: )->Bool --
   Matches all text up to, and including, a single character that would belong to a word (letters, numbers, underscores).
   Does not consume matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruADigit_peek(  ){ additional pattern matching functions }
   */
   
   public final func thruADigit_peek
   (
      _ tail :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
      // Fail on empty string:
      
      guard cursor < endStr else {return false}

      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            ascii >= 48 && ascii <= 57   // '0' (48) ... '9' (57)
         {
            result = true
            incCursor()
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      cursor = saveStart
      
      if result
      {
         return tailGate( tail )
      }
      return false
      
   } // end thruADigit_peek
   
   /**
   thruADigit_peek(capture:\_: )->Bool --
   Matches all text up to, and including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruADigit_peek( capture:rs ){ additional pattern matching functions }
   */
   
   public final func thruADigit_peek
   (
      capture :RefSubstring,
      _ tail  :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
      // Fail on empty string:
      
      guard cursor < endStr else {return false}

      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            ascii >= 48 && ascii <= 57   // '0' (48) ... '9' (57)
         {
            result = true
            incCursor()
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      if result
      {
         capture.s = haystack[saveStart..<cursor]
         cursor    = saveStart
         return tailGate( tail )
      }
      
      cursor = saveStart // Restore on failure
      return false
   } // end thruADigit_peek (capturing version)
      


   //--------------------------------------------------------------------------

   /**
   oneAlphanum(_:_)->Bool --
   Matches a single **ASCII alphanumeric** character: '0'–'9', 'A'–'Z', or 'a'–'z'.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if one ASCII alphanumeric matches, and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneAlphanum(){ additional pattern matching functions }
   */
 
    public final func oneAlphanum
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let save = cursor
      var i    = cursor

      // Ensure there's at least one byte to read
      if i >= endStr
      {
         cursor = save
         return false
      }

      // Fast ASCII classification: digit or letter
      let b = haystack.utf8[i]
      let isDigit = (b >= 48 && b <= 57)        // '0'...'9'
      let isUpper = (b >= 65 && b <= 90)        // 'A'...'Z'
      let isLower = (b >= 97 && b <= 122)       // 'a'...'z'
      if !(isDigit || isUpper || isLower)
      {
         cursor = save
         return false
      }

      // Consume exactly one ASCII alphanumeric
      haystack.utf8.formIndex(after: &i)
      cursor = i

      // Run the continuation
      if tailGate(tail)
      {
         return true
      }

      // Tail failed; roll back
      cursor = save
      return false
   }

   /**
   oneAlphanum(capture:\_:)->Bool -- Capturing version
   Matches a single **ASCII alphanumeric** character: '0'–'9', 'A'–'Z', or 'a'–'z'.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if one ASCII alphanumeric matches, and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneAlphanum( capture:capture ){ additional pattern matching functions }
   */
 
    public final func oneAlphanum
   (
      capture  :RefSubstring,
      _ tail   : PatClosure = { true }
   ) -> Bool
   {
      let save = cursor
      var i    = cursor

      // Ensure there's at least one byte to read
      if i >= endStr
      {
         cursor = save
         return false
      }

      // Fast ASCII classification: digit or letter
      let b = haystack.utf8[i]
      let isDigit = (b >= 48 && b <= 57)        // '0'...'9'
      let isUpper = (b >= 65 && b <= 90)        // 'A'...'Z'
      let isLower = (b >= 97 && b <= 122)       // 'a'...'z'
      if !(isDigit || isUpper || isLower)
      {
         cursor = save
         return false
      }

      // Consume exactly one ASCII alphanumeric
      
      haystack.utf8.formIndex(after: &i)
      cursor = i

      capture.s = haystack[ save..<cursor]
      
      // Run the continuation
      if tailGate(tail)
      {
         return true
      }

      // Tail failed; roll back
      
      cursor = save
      return false
   }

   /**
   oneAlphanum_peek(_:_)->Bool -- Peeking version
   Matches a single **ASCII alphanumeric** character: '0'–'9', 'A'–'Z', or 'a'–'z'.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if one ASCII alphanumeric matches, and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneAlphanum_peek(){ additional pattern matching functions }
   */
 
    public final func oneAlphanum_peek
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let save = cursor
      var i    = cursor

      // Ensure there's at least one byte to read
      
      if i >= endStr
      {
         return false
      }

      // Fast ASCII classification: digit or letter
      
      let b = haystack.utf8[i]
      let isDigit = (b >= 48 && b <= 57)        // '0'...'9'
      let isUpper = (b >= 65 && b <= 90)        // 'A'...'Z'
      let isLower = (b >= 97 && b <= 122)       // 'a'...'z'
      if !(isDigit || isUpper || isLower)
      {
         return false
      }

      // Run the continuation
      
      if tailGate(tail)
      {
         return true
      }

      // Tail failed; roll back
      
      cursor = save
      return false
   }

   /**
   oneAlphanum_peek(capture:\_:)->Bool -- Peeking and capturing version
   Matches a single **ASCII alphanumeric** character: '0'–'9', 'A'–'Z', or 'a'–'z'.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if one ASCII alphanumeric matches, and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  oneAlphanum_peek( capture:capture ){ additional pattern matching functions }
   */
 
    public final func oneAlphanum_peek
   (
      capture  :RefSubstring,
      _ tail   : PatClosure = { true }
   ) -> Bool
   {
      let save = cursor
      var i    = cursor

      // Ensure there's at least one byte to read
      if i >= endStr
      {
         cursor = save
         return false
      }

      // Fast ASCII classification: digit or letter
      let b = haystack.utf8[i]
      let isDigit = (b >= 48 && b <= 57)        // '0'...'9'
      let isUpper = (b >= 65 && b <= 90)        // 'A'...'Z'
      let isLower = (b >= 97 && b <= 122)       // 'a'...'z'
      if !(isDigit || isUpper || isLower)
      {
         cursor = save
         return false
      }


      capture.s = haystack[ save...save]
      
      // Run the continuation
      
      if tailGate(tail)
      {
         return true
      }

      // Tail failed; roll back
      
      cursor = save
      return false
   }


   // ----------------------------------------------------------------------
   
   /**
   nTomAlphanum( n:_, m:_, _:_ )->Bool --
   Matches between «n» and «m» **ASCII alphanumeric** characters ('0'–'9', 'A'–'Z', 'a'–'z').
   Consumes the longest prefix up to «m», then runs the trailing closure; if it fails,
   backtracks down to the fence («n»).

   - parameter n:Int; Minimum number of ASCII alphanumeric characters to match.
   - parameter m:Int; Maximum number of ASCII alphanumeric characters to match.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if between «n» and «m» alphanumerics match and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(m)
   - Usage:  nTomAlphanum( n: 2, m: 6 ){ additional pattern matching functions }
   */
   @inline(__always)
   public final func nTomAlphanum
   (
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      assert(n >= 0 && m >= 0, "nTomAlphanum requires non-negative bounds")
      assert(n <= m,           "nTomAlphanum requires n ≤ m")

      @inline(__always)
      func isAlnum(_ b: UInt8) -> Bool
      {
         (b >= 48 && b <= 57) || (b >= 65 && b <= 90) || (b >= 97 && b <= 122)
      }

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // Phase 1: meet n
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isAlnum(b)
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // Phase 2: greedy to m
      while cnt < m
      {
         if i >= endStr { break }
         let b = haystack.utf8[i]
         if !isAlnum(b) { break }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // Phase 3: tail + backtrack to fence
      while true
      {
         cursor = i
         if tailGate(tail) { return true }

         if cnt == n
         {
            cursor = save
            return false
         }

         haystack.utf8.formIndex(before: &i)
         cnt &-= 1
      }
   }

   /**
   nTomAlphanum( n:_, m:_, capture:_, _:_ )->Bool --
   Matches between «n» and «m» **ASCII alphanumeric** characters and captures the span.
   Consumes the longest prefix up to «m», tries the tail, and backtracks to the fence («n») if needed.

   - parameter n:Int; Minimum number of ASCII alphanumeric characters to match.
   - parameter m:Int; Maximum number of ASCII alphanumeric characters to match.
   - parameter capture:Substring; Places matched string here (upon success).
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if match+tail succeed; capture holds the matched span)
   - Author: Randall Hyde
   - Complexity: O(m)
   - Usage:  nTomAlphanum( n:2, m:8, capture:&s ){ ... }
   */
   @inline(__always)
   public final func nTomAlphanum
   (
      n       : Int,
      m       : Int,
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      assert(n >= 0 && m >= 0, "nTomAlphanum(capture:) requires non-negative bounds")
      assert(n <= m,           "nTomAlphanum(capture:) requires n ≤ m")

      @inline(__always)
      func isAlnum(_ b: UInt8) -> Bool
      {
         (b >= 48 && b <= 57) || (b >= 65 && b <= 90) || (b >= 97 && b <= 122)
      }

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // Phase 1: meet n
      
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isAlnum(b)
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // Phase 2: greedy to m
      
      while cnt < m
      {
         if i >= endStr { break }
         let b = haystack.utf8[i]
         if !isAlnum(b) { break }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // Phase 3: tail + backtrack to fence
      
      while true
      {
         cursor = i
         let endIndex = i
         if tailGate(tail)
         {
            capture.s = haystack[save..<endIndex]
            return true
         }

         if cnt == n
         {
            cursor = save
            return false
         }

         haystack.utf8.formIndex(before: &i)
         cnt &-= 1
      }
   }

   /**
   nTomAlphanum_lazy( n:_, m:_, _:_ )->Bool --
   Lazy version: matches between «n» and «m» **ASCII alphanumeric** characters,
   preferring the fewest needed for the trailing closure to succeed.

   - parameter n:Int; Minimum number of ASCII alphanumeric characters to match.
   - parameter m:Int; Maximum number of ASCII alphanumeric characters to allow.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if a minimal-length match in [n,m] lets the tail succeed)
   - Author: Randall Hyde
   - Complexity: O(m)
   - Usage:  nTomAlphanum_lazy( n:1, m:6 ){ ... }
   */
   @inline(__always)
   public final func nTomAlphanum_lazy
   (
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      assert(n >= 0 && m >= 0, "nTomAlphanum_lazy requires non-negative bounds")
      assert(n <= m,           "nTomAlphanum_lazy requires n ≤ m")

      @inline(__always)
      func isAlnum(_ b: UInt8) -> Bool
      {
         (b >= 48 && b <= 57) || (b >= 65 && b <= 90) || (b >= 97 && b <= 122)
      }

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // Phase 1: meet n
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isAlnum(b)
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // Phase 2: lazily try tail; grow ≤ m only if needed
      
      while true
      {
         cursor = i
         if tailGate(tail) { return true }

         if cnt == m
         {
            cursor = save
            return false
         }
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isAlnum(b)
         {
            cursor = save
            return false
         }

         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }
   }

   /**
   nTomAlphanum_lazy( n:_, m:_, capture:_, _:_ )->Bool --
   Lazy + capture version: matches between «n» and «m» **ASCII alphanumeric** characters,
   capturing the minimal span that allows the trailing closure to succeed.

   - parameter n:Int; Minimum number of ASCII alphanumeric characters to match.
   - parameter m:Int; Maximum number of ASCII alphanumeric characters to allow.
   - parameter capture:Substring; Places matched string here (upon success).
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if a minimal-length match in [n,m] lets the tail succeed; capture holds that span)
   - Author: Randall Hyde
   - Complexity: O(m)
   - Usage:   nTomAlphanum_lazy( n:1, m:6, capture:&s ){ ... }
   */
   @inline(__always)
   public final func nTomAlphanum_lazy
   (
      n       : Int,
      m       : Int,
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      assert(n >= 0 && m >= 0, "nTomAlphanum_lazy(capture:) requires non-negative bounds")
      assert(n <= m,           "nTomAlphanum_lazy(capture:) requires n ≤ m")

      @inline(__always)
      func isAlnum(_ b: UInt8) -> Bool
      {
         (b >= 48 && b <= 57) || (b >= 65 && b <= 90) || (b >= 97 && b <= 122)
      }

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // Phase 1: meet n
      
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isAlnum(b)
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // Phase 2: lazily try tail; grow ≤ m only if needed
      
      while true
      {
         cursor = i
         capture.s = haystack[save..<cursor]
         if tailGate(tail) {return true}

         if cnt == m
         {
            cursor = save
            return false
         }
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isAlnum(b)
         {
            cursor = save
            return false
         }

         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }
   }

   /**
   nTomAlphanum_peek( n:_, m:_, _:_ )->Bool --
   Peek version: verifies (without consuming) that at least «n» upcoming characters
   are **ASCII alphanumeric**. Does not consume matched text.

   - parameter n:Int; Minimum number of ASCII alphanumeric characters to verify.
   - parameter m:Int; Maximum bound (ignored for non-capturing peek).
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if at least «n» alphanumerics are present and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nTomAlphanum_peek( n: 3, m: 5 ){ ... }
   */
   @inline(__always)
   public final func nTomAlphanum_peek
   (
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      assert(n >= 0 && m >= 0, "nTomAlphanum_peek requires non-negative bounds")
      assert(n <= m,           "nTomAlphanum_peek requires n ≤ m")

      @inline(__always)
      func isAlnum(_ b: UInt8) -> Bool
      {
         (b >= 48 && b <= 57) || (b >= 65 && b <= 90) || (b >= 97 && b <= 122)
      }

      let save = cursor
      var i    = cursor
      var k    = 0

      // Only verify the minimum «n»
      
      while k < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isAlnum(b)
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         k &+= 1
      }

      // Peek semantics: do not consume
      
      cursor = save
      return tailGate(tail)
   }

   /**
   nTomAlphanum_peek( n:_, m:_, capture:_, _:_ )->Bool --
   Peek + capture version: scans **ASCII alphanumeric** characters (at least «n», up to «m»),
   captures that span, and does not consume input. Useful for lookahead with capture.

   - parameter n:Int; Minimum number of ASCII alphanumeric characters to verify.
   - parameter m:Int; Maximum number of ASCII alphanumeric characters to include in capture.
   - parameter capture:Substring; Places matched (peeked) string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if the lookahead succeeds and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(m)
   - Usage:   nTomAlphanum_peek( n:1, m:8, capture:&s ){ ... }
   */
   @inline(__always)
   public final func nTomAlphanum_peek
   (
      n       : Int,
      m       : Int,
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      assert(n >= 0 && m >= 0, "nTomAlphanum_peek(capture:) requires non-negative bounds")
      assert(n <= m,           "nTomAlphanum_peek(capture:) requires n ≤ m")

      @inline(__always)
      func isAlnum(_ b: UInt8) -> Bool
      {
         (b >= 48 && b <= 57) || (b >= 65 && b <= 90) || (b >= 97 && b <= 122)
      }

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // Ensure at least n
      
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isAlnum(b)
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // Optionally extend up to m for capture
      
      while cnt < m
      {
         if i >= endStr { break }
         let b = haystack.utf8[i]
         if !isAlnum(b) { break }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // Peek semantics: do not consume
      
      cursor = save
      capture.s = haystack[save..<i]
      return tailGate(tail)
   }


   //-------------------------------------------------------------------------
   
   // MARK: - zeroOrOneAlphanum

   /**
   zeroOrOneAlphanum(_:_)->Bool --
   Matches **zero or one** ASCII alphanumeric character ('0'–'9', 'A'–'Z', 'a'–'z').

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 0..1 alphanumeric matches and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  zeroOrOneAlphanum(){ additional pattern-matching functions }
   */
   @inline(__always)
   public final func zeroOrOneAlphanum
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum(n: 0, m: 1, tail)
   }

   /**
   zeroOrOneAlphanum(capture:_, _:_)->Bool --
   Matches **zero or one** ASCII alphanumeric character and captures it if present.

   - parameter capture:Substring; Places matched string here (empty if none).
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 0..1 alphanumeric matches and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  var s: Substring="*"; zeroOrOneAlphanum(capture:&s){ ... }
   */
   @inline(__always)
   public final func zeroOrOneAlphanum
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum(n: 0, m: 1, capture:capture, tail)
   }

   /**
   zeroOrOneAlphanum_lazy(_:_)->Bool --
   Lazy version: prefers to match **zero**, only taking one ASCII alphanumeric if needed by the tail.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 0..1 alphanumeric minimally matches and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  zeroOrOneAlphanum_lazy(){ ... }
   */
   @inline(__always)
   public final func zeroOrOneAlphanum_lazy
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_lazy(n: 0, m: 1, tail)
   }

   /**
   zeroOrOneAlphanum_lazy(capture:_, _:_)->Bool --
   Lazy + capture: prefers **zero**, capturing the single character only if required.

   - parameter capture:Substring; Places matched string here (empty if none).
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 0..1 alphanumeric minimally matches and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  var s: Substring="*"; zeroOrOneAlphanum_lazy(capture:&s){ ... }
   */
   @inline(__always)
   public final func zeroOrOneAlphanum_lazy
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_lazy(n: 0, m: 1, capture:capture, tail)
   }

   /**
   zeroOrOneAlphanum_peek(_:_)->Bool --
   Peek version: checks (without consuming) for **zero or one** ASCII alphanumeric.
   Does not consume matched text.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (always true with respect to 0..1 availability; result still depends on tail)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  zeroOrOneAlphanum_peek(){ ... }
   */
   @inline(__always)
   public final func zeroOrOneAlphanum_peek
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_peek(n: 0, m: 1, tail)
   }

   /**
   zeroOrOneAlphanum_peek(capture:_, _:_)->Bool --
   Peek + capture: records up to **one** ASCII alphanumeric without consuming.
   Does not consume matched text.

   - parameter capture:Substring; Places matched (peeked) string here (empty if none).
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if tail succeeds; capture holds 0..1 char peeked)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  var s: Substring="*"; zeroOrOneAlphanum_peek(capture:&s){ ... }
   */
   @inline(__always)
   public final func zeroOrOneAlphanum_peek
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_peek(n: 0, m: 1, capture:capture, tail)
   }



   // MARK: - zeroOrMoreAlphanum

   /**
   zeroOrMoreAlphanum(_:_)->Bool --
   Matches **zero or more** ASCII alphanumeric characters.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 0..∞ alphanumerics match and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(k) where k is the number of consumed characters
   - Usage:  zeroOrMoreAlphanum(){ ... }
   */
   @inline(__always)
   public final func zeroOrMoreAlphanum
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum(n: 0, m: Int.max, tail)
   }

   /**
   zeroOrMoreAlphanum(capture:_, _:_)->Bool --
   Matches **zero or more** ASCII alphanumeric characters and captures the span.

   - parameter capture:Substring; Places matched string here (possibly empty).
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 0..∞ alphanumerics match and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(k)
   - Usage:  var s: Substring="*"; zeroOrMoreAlphanum(capture:&s){ ... }
   */
   @inline(__always)
   public final func zeroOrMoreAlphanum
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum(n: 0, m: Int.max, capture:capture, tail)
   }

   /**
   zeroOrMoreAlphanum_lazy(_:_)->Bool --
   Lazy version: matches **as few as possible** (starting at zero), growing only if required by the tail.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if a minimal-length 0..∞ match allows the tail to succeed)
   - Author: Randall Hyde
   - Complexity: O(k)
   - Usage:  zeroOrMoreAlphanum_lazy(){ ... }
   */
   @inline(__always)
   public final func zeroOrMoreAlphanum_lazy
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_lazy(n: 0, m: Int.max, tail)
   }

   /**
   zeroOrMoreAlphanum_lazy(capture:_, _:_)->Bool --
   Lazy + capture: captures the **minimal** span (possibly empty) that allows the tail to succeed.

   - parameter capture:Substring; Places matched string here (possibly empty).
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if minimal 0..∞ match + tail succeed; capture holds that span)
   - Author: Randall Hyde
   - Complexity: O(k)
   - Usage:  var s: Substring="*"; zeroOrMoreAlphanum_lazy(capture:&s){ ... }
   */
   @inline(__always)
   public final func zeroOrMoreAlphanum_lazy
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_lazy(n: 0, m: Int.max, capture:capture, tail)
   }

   /**
   zeroOrMoreAlphanum_peek(_:_)->Bool --
   Peek version: checks (without consuming) for **zero or more** ASCII alphanumerics.
   Does not consume matched text.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (always true w.r.t availability; result depends on tail)
   - Author: Randall Hyde
   - Complexity: O(1) for check; may scan if tail demands lookahead
   - Usage:  zeroOrMoreAlphanum_peek(){ ... }
   */
   @inline(__always)
   public final func zeroOrMoreAlphanum_peek
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_peek(n: 0, m: Int.max, tail)
   }

   /**
   zeroOrMoreAlphanum_peek(capture:_, _:_)->Bool --
   Peek + capture: records the longest run of **zero or more** alphanumerics without consuming.
   Does not consume matched text.

   - parameter capture:Substring; Places matched (peeked) string here (possibly empty).
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if tail succeeds; capture holds 0..∞ peeked span)
   - Author: Randall Hyde
   - Complexity: O(k)
   - Usage:  var s: Substring="*"; zeroOrMoreAlphanum_peek(capture:&s){ ... }
   */
   @inline(__always)
   public final func zeroOrMoreAlphanum_peek
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_peek(n: 0, m: Int.max, capture:capture, tail)
   }



   // MARK: - oneOrMoreAlphanum

   /**
   oneOrMoreAlphanum(_:_)->Bool --
   Matches **one or more** ASCII alphanumeric characters.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 1..∞ alphanumerics match and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(k)
   - Usage:  oneOrMoreAlphanum(){ ... }
   */
   @inline(__always)
   public final func oneOrMoreAlphanum
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum(n: 1, m: Int.max, tail)
   }

   /**
   oneOrMoreAlphanum(capture:_, _:_)->Bool --
   Matches **one or more** ASCII alphanumeric characters and captures the span.

   - parameter capture:Substring; Places matched string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 1..∞ alphanumerics match and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(k)
   - Usage:  var s: Substring="*"; oneOrMoreAlphanum(capture:&s){ ... }
   */
   @inline(__always)
   public final func oneOrMoreAlphanum
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum(n: 1, m: Int.max, capture:capture, tail)
   }

   /**
   oneOrMoreAlphanum_lazy(_:_)->Bool --
   Lazy version: matches the **fewest** alphanumerics (≥1) that allow the tail to succeed.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if a minimal 1..∞ match allows the tail to succeed)
   - Author: Randall Hyde
   - Complexity: O(k)
   - Usage:  oneOrMoreAlphanum_lazy(){ ... }
   */
   @inline(__always)
   public final func oneOrMoreAlphanum_lazy
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_lazy(n: 1, m: Int.max, tail)
   }

   /**
   oneOrMoreAlphanum_lazy(capture:_, _:_)->Bool --
   Lazy + capture: captures the **minimal** 1..∞ span that allows the tail to succeed.

   - parameter capture:Substring; Places matched string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if minimal 1..∞ match + tail succeed; capture holds that span)
   - Author: Randall Hyde
   - Complexity: O(k)
   - Usage:  var s: Substring="*"; oneOrMoreAlphanum_lazy(capture:&s){ ... }
   */
   @inline(__always)
   public final func oneOrMoreAlphanum_lazy
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_lazy(n: 1, m: Int.max, capture:capture, tail)
   }

   /**
   oneOrMoreAlphanum_peek(_:_)->Bool --
   Peek version: verifies (without consuming) that **one or more** alphanumerics follow.
   Does not consume matched text.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ≥1 alphanumeric present and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(k) to check
   - Usage:  oneOrMoreAlphanum_peek(){ ... }
   */
   @inline(__always)
   public final func oneOrMoreAlphanum_peek
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_peek(n: 1, m: Int.max, tail)
   }

   /**
   oneOrMoreAlphanum_peek(capture:_, _:_)->Bool --
   Peek + capture: records the run of **one or more** alphanumerics without consuming.
   Does not consume matched text.

   - parameter capture:Substring; Places matched (peeked) string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if tail succeeds; capture holds ≥1 peeked chars)
   - Author: Randall Hyde
   - Complexity: O(k)
   - Usage:  var s: Substring="*"; oneOrMoreAlphanum_peek(capture:&s){ ... }
   */
   @inline(__always)
   public final func oneOrMoreAlphanum_peek
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_peek(n: 1, m: Int.max, capture:capture, tail)
   }



   // MARK: - nAlphanum (exact-n)

   /**
   nAlphanum(n:_, _:_)->Bool --
   Matches **exactly n** ASCII alphanumeric characters.

   - parameter n:Int; Exact number of alphanumerics to match.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if exactly n alphanumerics match and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nAlphanum(n:3){ ... }
   */
   @inline(__always)
   public final func nAlphanum
   (
      n      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum(n: n, m: n, tail)
   }

   /**
   nAlphanum(n:_, capture:_, _:_)->Bool --
   Matches **exactly n** ASCII alphanumeric characters and captures the span.

   - parameter n:Int; Exact number of alphanumerics to match.
   - parameter capture:Substring; Places matched string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if exactly n alphanumerics match and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  var s: Substring="*"; nAlphanum(n:4, capture:&s){ ... }
   */
   @inline(__always)
   public final func nAlphanum
   (
      n        : Int,
      capture  : RefSubstring,
      _ tail   : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum(n: n, m: n, capture:capture, tail)
   }

   /**
   nAlphanum_lazy(n:_, _:_)->Bool --
   Lazy exact-n (same effect as eager since n == m). Matches **exactly n** characters.

   - parameter n:Int; Exact number of alphanumerics to match.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if exactly n alphanumerics match and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nAlphanum_lazy(n:2){ ... }
   */
   @inline(__always)
   public final func nAlphanum_lazy
   (
      n      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_lazy(n: n, m: n, tail)
   }

   /**
   nAlphanum_lazy(n:_, capture:_, _:_)->Bool --
   Lazy + capture exact-n. Matches **exactly n** and captures the span.

   - parameter n:Int; Exact number of alphanumerics to match.
   - parameter capture:Substring; Places matched string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if exactly n alphanumerics match and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  var s: Substring="*"; nAlphanum_lazy(n:5, capture:&s){ ... }
   */
   @inline(__always)
   public final func nAlphanum_lazy
   (
      n        : Int,
      capture  : RefSubstring,
      _ tail   : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_lazy(n: n, m: n, capture:capture, tail)
   }

   /**
   nAlphanum_peek(n:_, _:_)->Bool --
   Peek version: verifies (without consuming) that **exactly n** alphanumerics follow.
   Does not consume matched text.

   - parameter n:Int; Exact number of alphanumerics to verify.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if exactly n alphanumerics are present and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nAlphanum_peek(n:3){ ... }
   */
   @inline(__always)
   public final func nAlphanum_peek
   (
      n      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_peek(n: n, m: n, tail)
   }

   /**
   nAlphanum_peek(n:_, capture:_, _:_)->Bool --
   Peek + capture exact-n: records **exactly n** alphanumerics without consuming.
   Does not consume matched text.

   - parameter n:Int; Exact number of alphanumerics to verify.
   - parameter capture:Substring; Places matched (peeked) string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if tail succeeds; capture holds the peeked span)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  var s: Substring="*"; nAlphanum_peek(n:2, capture:&s){ ... }
   */
   @inline(__always)
   public final func nAlphanum_peek
   (
      n        : Int,
      capture  : RefSubstring,
      _ tail   : PatClosure = { true }
   ) -> Bool
   {
      return nTomAlphanum_peek(n: n, m: n, capture:capture, tail)
   }




   // ------------------------------------------------------------------------
   // ASCII Hexadecimal digit character set tests:
   //
   // Hex digits: '0'–'9', 'A'–'F', 'a'–'f'
   //

   /**
   aHexDigit(_:_)->Bool --
   Matches a single ASCII hexadecimal digit ('0'–'9', 'A'–'F', 'a'–'f').

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if one ASCII hex digit matches, and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  aHexDigit(){ additional pattern matching functions }
   */
   @inline(__always)
   public final func aHexDigit
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let save = cursor
      var i    = cursor

      if i >= endStr
      {
         return false
      }

      @inline(__always)
      func isHex(_ b: UInt8) -> Bool
      {
         // '0'..'9', 'A'..'F', 'a'..'f'
         (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
      }

      let b = haystack.utf8[i]
      if !isHex(b)
      {
         cursor = save
         return false
      }

      // Consume exactly one ASCII hex digit (1 byte)
      haystack.utf8.formIndex(after: &i)
      cursor = i

      if tailGate(tail)
      {
         return true
      }

      // Tail failed; roll back
      cursor = save
      return false
   }


   /**
   nHexADigit(n:_)->Bool --
   Matches exactly n ASCII hexadecimal digits.

   - parameter n:Int; Exact number of ASCII hex digits to match.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if exactly n hex digits match and the trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nHexADigit( n:4 ){ additional pattern matching functions }
   */
   @inline(__always)
   public final func nHexADigit
   (
      n      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomHexADigit(n: n, m: n, tail)
   }


   /**
   nHexADigit(n:capture:_)->Bool --
   Matches exactly n ASCII hexadecimal digits and captures the matched span.

   - parameter n:Int; Exact number of ASCII hex digits to match.
   - parameter capture:Substring; Places matched string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if exactly n hex digits match and trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nHexADigit( n:2, capture:&s ){ ... }
   */
   @inline(__always)
   public final func nHexADigit
   (
      n       : Int,
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomHexADigit(n: n, m: n, capture:capture, tail)
   }


   /**
   nTomHexADigit(n:m:_)->Bool --
   Matches n to m ASCII hexadecimal digits.

   - parameter n:Int; Minimum number of hex digits.
   - parameter m:Int; Maximum number of hex digits.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if n..m hex digits match and trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n), dependent on the length of the match.
   - Usage:  nTomHexADigit( n:n, m:m ){ additional pattern matching functions }
   */
   @inline(__always)
   public final func nTomHexADigit
   (
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Programmer errors
      assert(n >= 0 && m >= 0, "nTomAHexDigit requires non-negative bounds")
      assert(n <= m,           "nTomAHexDigit requires n ≤ m")

      @inline(__always)
      func isHex(_ b: UInt8) -> Bool
      {
         // '0'..'9', 'A'..'F', 'a'..'f'
         (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
      }

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // ---- Phase 1: satisfy the minimum n ----
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isHex(b)
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Phase 2: greedily extend up to m ----
      while cnt < m
      {
         if i >= endStr { break }
         let b = haystack.utf8[i]
         if !isHex(b) { break }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Phase 3: tail + backtrack down to the fence (n) ----
      while true
      {
         cursor = i
         if tailGate(tail)
         {
            return true
         }

         // If at fence, fail
         if cnt == n
         {
            cursor = save
            return false
         }

         // Back up one ASCII hex digit (1 byte)
         haystack.utf8.formIndex(before: &i)
         cnt &-= 1
      }
   }


   /**
   nTomHexADigit_lazy(n:m:_)->Bool --
   Matches n to m ASCII hexadecimal digits. Lazy evaluation.

   - parameter n:Int; Minimum number of hex digits.
   - parameter m:Int; Maximum number of hex digits.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if n..m hex digits match and trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nTomHexADigit_lazy( n:n, m:m ){ additional pattern matching functions }
   */
   @inline(__always)
   public final func nTomHexADigit_lazy
   (
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Programmer errors
      assert(n >= 0 && m >= 0, "nTomHexADigit_lazy requires non-negative bounds")
      assert(n <= m,           "nTomHexADigit_lazy requires n ≤ m")

      @inline(__always)
      func isHex(_ b: UInt8) -> Bool
      {
         (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
      }

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // ---- Phase 1: satisfy the minimum n ----
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isHex(b)
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Phase 2 (lazy): try tail first; only consume more if tail fails ----
      while true
      {
         cursor = i
         if tailGate(tail)
         {
            return true
         }

         // Tail failed; if we've reached m, or next isn't hex, fail
         if cnt == m
         {
            cursor = save
            return false
         }
         if i >= endStr
         {
            cursor = save
            return false
         }

         let b = haystack.utf8[i]
         if !isHex(b)
         {
            cursor = save
            return false
         }

         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }
   }


   /**
   nTomHexADigit_peek(n:m:_)->Bool --
   Matches n to m ASCII hexadecimal digits. Does not consume matched text.

   - parameter n:Int; Minimum number of hex digits.
   - parameter m:Int; Maximum number of hex digits.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if n..m hex digits peek-match and trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nTomHexADigit_peek( n:n, m:m ){ additional pattern matching functions }
   */
   @inline(__always)
   public final func nTomHexADigit_peek
   (
      n      : Int,
      m      : Int,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      // Programmer errors
      assert(n >= 0 && m >= 0, "nTomHexADigit_peek requires non-negative bounds")
      assert(n <= m,           "nTomHexADigit_peek requires n ≤ m")

      @inline(__always)
      func isHex(_ b: UInt8) -> Bool
      {
         (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
      }

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // ---- Peek Phase 1: ensure at least n hex digits ----
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isHex(b)
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Peek semantics: do not consume; run tail at original position ----
      cursor = save
      return tailGate(tail)
   }


   /**
   nTomHexADigit(n:m:capture:_)->Bool --
   Matches n to m ASCII hexadecimal digits and captures matched text.

   - parameter n:Int; Minimum number of hex digits.
   - parameter m:Int; Maximum number of hex digits.
   - parameter capture:Substring; Places matched string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if match+tail succeed; capture holds the matched span)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nTomHexADigit( n:n, m:m, capture:&s ){ additional pattern matching functions }
   */
   @inline(__always)
   public final func nTomHexADigit
   (
      n       : Int,
      m       : Int,
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      // Bounds sanity
      assert(n >= 0 && m >= 0, "nTomHexADigit(capture:) requires non-negative bounds")
      assert(n <= m,           "nTomHexADigit(capture:) requires n ≤ m")

      @inline(__always)
      func isHex(_ b: UInt8) -> Bool
      {
         (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
      }

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // ---- Phase 1: satisfy the minimum n ----
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isHex(b)
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Phase 2: greedy up to m ----
      while cnt < m
      {
         if i >= endStr { break }
         let b = haystack.utf8[i]
         if !isHex(b) { break }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Phase 3: tail + backtrack down to the fence (n) ----
      while true
      {
         // Commit current match length, run tail
         cursor = i
         capture.s = haystack[save..<cursor]
         if tailGate(tail) {return true}

         // Need to backtrack? stop at fence n
         if cnt == n
         {
            cursor = save
            return false
         }

         // Back up one ASCII hex digit (1 byte)
         haystack.utf8.formIndex(before: &i)
         cnt &-= 1
      }
   }


   /**
   nTomHexADigit_lazy(n:m:capture:_)->Bool --
   Matches n to m ASCII hexadecimal digits and captures matched text. Lazy matching.

   - parameter n:Int; Minimum number of hex digits.
   - parameter m:Int; Maximum number of hex digits.
   - parameter capture:Substring; Places matched string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if match+tail succeed; capture holds the matched span)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nTomHexADigit_lazy( n:n, m:m, capture:&s ){ additional pattern matching functions }
   */
   @inline(__always)
   public final func nTomHexADigit_lazy
   (
      n       : Int,
      m       : Int,
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      // Bounds sanity
      assert(n >= 0 && m >= 0, "nTomHexADigit_lazy(capture:) requires non-negative bounds")
      assert(n <= m,           "nTomHexADigit_lazy(capture:) requires n ≤ m")

      @inline(__always)
      func isHex(_ b: UInt8) -> Bool
      {
         (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
      }

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // ---- Phase 1: satisfy the minimum n ----
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isHex(b)
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Phase 2 (lazy): try tail first; only consume more if tail fails ----
      while true
      {
         cursor = i
         capture.s = haystack[save..<cursor]
         if tailGate(tail) {return true}

         // Tail failed; if we've reached m, or next isn't hex, fail
         if cnt == m
         {
            cursor = save
            return false
         }
         if i >= endStr
         {
            cursor = save
            return false
         }

         let b = haystack.utf8[i]
         if !isHex(b)
         {
            cursor = save
            return false
         }

         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }
   }


   /**
   nTomHexADigit_peek(n:m:capture:_)->Bool --
   Matches n to m ASCII hexadecimal digits and captures matched text. Does not consume matched text.

   - parameter n:Int; Minimum number of hex digits.
   - parameter m:Int; Maximum number of hex digits.
   - parameter capture:Substring; Places matched (peeked) string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if peek-match+tail succeed; capture holds the matched span)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  nTomHexADigit_peek( n:n, m:m, capture:&s ){ additional pattern matching functions }
   */
   @inline(__always)
   public final func nTomHexADigit_peek
   (
      n       : Int,
      m       : Int,
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      // Bounds sanity
      assert(n >= 0 && m >= 0, "nTomHexADigit_peek(capture:) requires non-negative bounds")
      assert(n <= m,           "nTomHexADigit_peek(capture:) requires n ≤ m")

      @inline(__always)
      func isHex(_ b: UInt8) -> Bool
      {
         (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
      }

      let save = cursor
      var i    = cursor
      var cnt  = 0

      // ---- Peek Phase 1: ensure at least n hex digits ----
      while cnt < n
      {
         if i >= endStr
         {
            cursor = save
            return false
         }
         let b = haystack.utf8[i]
         if !isHex(b)
         {
            cursor = save
            return false
         }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Peek Phase 2: (optional) extend up to m for capture span ----
      while cnt < m
      {
         if i >= endStr { break }
         let b = haystack.utf8[i]
         if !isHex(b) { break }
         haystack.utf8.formIndex(after: &i)
         cnt &+= 1
      }

      // ---- Peek semantics: do not consume; run tail at original cursor ----
      cursor = save
      capture.s = haystack[save..<i]
      return tailGate(tail)
   }


   // ------------------------------------------------------------------------
   // Convenience wrappers using nTomHexDigit:

   /**
   zeroOrOneHexADigit(_:_)->Bool --
   Matches zero or one ASCII hexadecimal digit.
   
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 0..1 hex digits match and trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  zeroOrOneHexADigit(){ additional pattern matching functions }
   */
   @inline(__always)
   public final func zeroOrOneHexDigit
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomHexADigit(n: 0, m: 1, tail)
   }

   /**
   zeroOrOneHexADigit(capture:_)->Bool --
   Matches zero or one ASCII hexadecimal digit and captures the matched span.

   - parameter capture:Substring; Places matched string here (empty on zero-length match).
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 0..1 hex digits match and trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  zeroOrOneHexDigit( capture:&s ){ ... }
   */
   @inline(__always)
   public final func zeroOrOneHexADigit
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomHexADigit(n: 0, m: 1, capture:capture, tail)
   }

   /**
   zeroOrMoreHexADigit(_:_)->Bool --
   Matches zero or more ASCII hexadecimal digits.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 0..∞ hex digits match and trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrMoreHexADigit(){ additional pattern matching functions }
   */
   @inline(__always)
   public final func zeroOrMoreHexADigit
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomHexADigit(n: 0, m: Int.max, tail)
   }

   /**
   zeroOrMoreHexADigit(capture:_)->Bool --
   Matches zero or more ASCII hexadecimal digits and captures the matched span.

   - parameter capture:Substring; Places matched string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 0..∞ hex digits match and trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  zeroOrMoreHexADigit( capture:&s ){ ... }
   */
   @inline(__always)
   public final func zeroOrMoreHexADigit
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomHexADigit(n: 0, m: Int.max, capture:capture, tail)
   }

   /**
   oneOrMoreHexADigit(_:_)->Bool --
   Matches one or more ASCII hexadecimal digits.

   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 1..∞ hex digits match and trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  oneOrMoreHexADigit(){ additional pattern matching functions }
   */
   @inline(__always)
   public final func oneOrMoreHexADigit
   (
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      return nTomHexADigit(n: 1, m: Int.max, tail)
   }

   /**
   oneOrMoreHexADigit(capture:_)->Bool --
   Matches one or more ASCII hexadecimal digits and captures the matched span.

   - parameter capture:Substring; Places matched string here.
   - parameter tail:(()->Bool)->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if 1..∞ hex digits match and trailing closure also returns true)
   - Author: Randall Hyde
   - Complexity: O(n)
   - Usage:  oneOrMoreHexADigit( capture:&s ){ ... }
   */
   @inline(__always)
   public final func oneOrMoreHexADigit
   (
      capture : RefSubstring,
      _ tail  : PatClosure = { true }
   ) -> Bool
   {
      return nTomHexADigit(n: 1, m: Int.max, capture:capture, tail)
   }


   //--------------------------------------------------------------------------
   
   /**
   uptoHexADigit(\_: )->Bool --
   Matches all text up to, but not including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  uptoADigit(  ){ additional pattern matching functions }
   */
   
   public final func uptoHexADigit
   (
      _ tail :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
         @inline(__always)
         func isHex(_ b: UInt8) -> Bool
         {
            (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
         }

      
      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            isHex( ascii )
         {
            result = true
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string:
      if result && tailGate( tail )
      {
         return true
      }

      // Failed, so restore cursor:
      cursor = saveStart
      return false
   } // end upToHexADigit
   
   /**
   uptoHexADigit(capture:\_: )->Bool --
   Matches all text up to, but not including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  uptoHexADigit( capture:rs ){ additional pattern matching functions }
   */
   
   public final func uptoHexADigit
   (
      capture :RefSubstring,
      _ tail  :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
         @inline(__always)
         func isHex(_ b: UInt8) -> Bool
         {
            (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
         }

      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            isHex( ascii )
         {
            result = true
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string:
      if result
      {
         capture.s = haystack[saveStart..<cursor]
         cursor    = saveStart
         if tailGate( tail )
         {
            return true
         }
      }
      
      // Failed, so restore cursor:
      cursor = saveStart
      return false
   } // end uptoHexADigit (capturing version)
   
   /**
   uptoHexADigit_peek(\_: )->Bool --
   Matches all text up to, but not including, a single character that would belong to a word (letters, numbers, underscores).
   Does not consume matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  uptoHexADigit_peek(  ){ additional pattern matching functions }
   */
   
   public final func uptoHexADigit_peek
   (
      _ tail :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
         @inline(__always)
         func isHex(_ b: UInt8) -> Bool
         {
            (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
         }

      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            isHex( ascii )
         {
            result = true
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      cursor = saveStart
      
      if result
      {
         return tailGate( tail )
      }
      return false
      
   } // end uptoHexADigit_peek

   
   /**
   uptoHexADigit_peek(capture:\_: )->Bool --
   Matches all text up to, but not including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  uptoADigit_peek( capture:rs ){ additional pattern matching functions }
   */
   
   public final func uptoHexADigit_peek
   (
      capture :RefSubstring,
      _ tail  :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
         @inline(__always)
         func isHex(_ b: UInt8) -> Bool
         {
            (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
         }

      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            isHex( ascii )
         {
            result = true
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      if result
      {
         capture.s = haystack[saveStart..<cursor]
         cursor    = saveStart
         return tailGate( tail )
      }
      
      cursor = saveStart // Restore on failure
      return false
   } // end uptoHexADigit_peek (capturing version)
   
   /**
   thruHexADigit(\_: )->Bool --
   Matches all text up to, and including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruHexADigit(  ){ additional pattern matching functions }
   */
   
   public final func thruHexADigit
   (
      _ tail :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
      // Fail on empty string:
      
      guard cursor < endStr else {return false}
      
         @inline(__always)
         func isHex(_ b: UInt8) -> Bool
         {
            (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
         }

      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            isHex( ascii )
         {
            result = true
            incCursor()
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string:
      
      if result && tailGate( tail )
      {
         return true
      }

      // Failed, so restore cursor:
      
      cursor = saveStart
      return false
   } // end thruHexADigit
      
   /**
   thruHexADigit(capture:\_: )->Bool --
   Matches all text up to, and including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruADigit( capture:rs ){ additional pattern matching functions }
   */
   
   public final func thruHexADigit
   (
      capture :RefSubstring,
      _ tail  :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
      // Fail on empty string:
      
      guard cursor < endStr else {return false}

         @inline(__always)
         func isHex(_ b: UInt8) -> Bool
         {
            (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
         }

      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            isHex( ascii )
         {
            result = true
            incCursor()
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string:
      if result
      {
         capture.s = haystack[saveStart..<cursor]
         cursor    = saveStart
         if tailGate( tail )
         {
            return true
         }
      }
      
      // Failed, so restore cursor:
      cursor = saveStart
      return false
   } // end thruADigit (capturing version)
   
   /**
   thruHexADigit_peek(\_: )->Bool --
   Matches all text up to, and including, a single character that would belong to a word (letters, numbers, underscores).
   Does not consume matched text.
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruHexADigit_peek(  ){ additional pattern matching functions }
   */
   
   public final func thruHexADigit_peek
   (
      _ tail :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
      // Fail on empty string:
      
      guard cursor < endStr else {return false}

         @inline(__always)
         func isHex(_ b: UInt8) -> Bool
         {
            (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
         }

      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            isHex( ascii )
         {
            result = true
            incCursor()
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      cursor = saveStart
      
      if result
      {
         return tailGate( tail )
      }
      return false
      
   } // end thruHexADigit_peek
   
   /**
   thruHexADigit_peek(capture:\_: )->Bool --
   Matches all text up to, and including, a single character that would belong to a word (letters, numbers, underscores).
   
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
   - returns: Bool (true if ch matches, and result from execution of trailing closure is also true)
   - Author: Randall Hyde
   - Complexity: O(1)
   - Usage:  thruHexADigit_peek( capture:rs ){ additional pattern matching functions }
   */
   
   public final func thruHexADigit_peek
   (
      capture :RefSubstring,
      _ tail  :PatClosure = {true}
   )->Bool
   {
      let saveStart = cursor
      var result    = true
      
      // Fail on empty string:
      
      guard cursor < endStr else {return false}

         @inline(__always)
         func isHex(_ b: UInt8) -> Bool
         {
            (b >= 48 && b <= 57) || (b >= 65 && b <= 70) || (b >= 97 && b <= 102)
         }

      while cursor < endStr
      {
         if let ascii = haystack[cursor].asciiValue,
            isHex( ascii )
         {
            result = true
            incCursor()
            break
         }
         else
         {
            result = false
            incCursor()
         }
      }
      
      // Try matching the rest of the string.
      // Because this is peeking, restore cursor:
      if result
      {
         capture.s = haystack[saveStart..<cursor]
         cursor    = saveStart
         return tailGate( tail )
      }
      
      cursor = saveStart // Restore on failure
      return false
   } // end thruHexADigit_peek (capturing version)
      

} // extension Pattern

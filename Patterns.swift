//
//  Patterns.swift
//  SPML


extension Pattern
{

   //-------------------------------------------------
   //
   // onePat-
   // Matches a single occurrence of a pattern.
   // Similar to putting parentheses around a
   // pattern.
   //
   // Call syntax:
   //
   // onePat(
   // {
   //     block of statements to execute go here
   // }){
   //     with tail closure continuing here...
   // }
   
   /**
   onePat( block:\_: )->Bool --
   Matches a single occurrence of a pattern (similar to putting parentheses around a pattern).
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  onePat( block:{block closure}  ){ additional pattern matching functions }
   - note: You can also pass the name of a function of type ( ( )->Bool )->Bool as the block closure.
   - note: The block closure executes onePat's tail closure as its own tail closure,
         in order to facilitate back-tracking.
   */
      
   @inline( __always )
   public final func onePat
   (
      block       :(PatClosure)->Bool,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     = false
      let tailCopy   = tail

      // Match the block pattern (and tail),
      // though fail if failFence is true:
      
      result =
            !failFence
         && block( tailCopy )
         && !failFence
         
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // onePat
   
   
   /**
   onePat_peek( block:\_: )->Bool --
   Matches a single occurrence of a pattern (similar to putting parentheses around a pattern). Does
   not consume the matched text.
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  onePat_peek( block:{block closure}  ){ additional pattern matching functions }
   - note: You can also pass the name of a function of type ( ( )->Bool )->Bool as the block closure.
   - note: The block closure executes onePat's tail closure as its own tail closure,
         in order to facilitate back-tracking.
   */
   
   @inline( __always )
   public final func onePat_peek
   (
      block       :(PatClosure)->Bool,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let saveEnd    = endStr
      var result     = false
      let tailCopy   = tail

      
         // After block executes, reset cursor
         // to the beginning:
         
         func tail2()->Bool
         {
            // Save end of string matched by block:
            
            cursor = saveStart
            return tailGate( tailCopy )
         } // tail2


      // Match the block pattern (and tail),
      // though fail if failFence is true:
      
      result =
            !failFence
         && block( tail2 )
         && !failFence
         
      return restoreIndexes(
         result,
         saveStart,
         saveEnd
      )
   } // onePat_peek
   
   
   /**
   onePat( block:capture:\_: )->Bool --
   Matches a single occurrence of a pattern (similar to putting parentheses around a pattern).
   Captures matched text
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the block of pattern matching code.
   - parameter capture:Matched string stored here. (Only for capture version.)
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  onePat( block:{block closure} capture:capture ){ additional pattern matching functions }
   - note: You can also pass the name of a function of type ( ( )->Bool )->Bool as the block closure.
   - note: The block closure executes onePat's tail closure as its own tail closure,
         in order to facilitate back-tracking.
   */
      
   
   @inline( __always )
   public final func onePat
   (
      block       :(PatClosure)->Bool,
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      
      // Insert saving the captured string
      // between the return from block and
      // the call to tail:
      
      func tail2()->Bool
      {
         capture.s = haystack[ saveStart..<cursor ]

         // Match the tail portion:
         
         return tailGate( tail )
      } // tail2
      
      return onePat( block:block, tail2 )
   } // onePat
   
   
   
   /**
   onePat_peek( block:capture:\_: )->Bool --
   Matches a single occurrence of a pattern (similar to putting parentheses around a pattern).
   Captures matched text, does not consume matched text.
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the block of pattern matching code.
   - parameter capture:Matched string stored here. (Only for capture version.)
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  onePat_peek( block:{block closure} capture:capture ){ additional pattern matching functions }
   - note: You can also pass the name of a function of type ( ( )->Bool )->Bool as the block closure.
   - note: The block closure executes onePat's tail closure as its own tail closure,
         in order to facilitate back-tracking.
   */
      
   @inline( __always )
   public final func onePat_peek
   (
      block       :(PatClosure)->Bool,
      capture     :RefSubstring,
      _ tail      :PatClosure = {true}
   )->Bool
   {
      let saveStart  = cursor
      let tailCopy   = tail
      
      // Insert saving the captured string
      // between the return from block and
      // the call to tail:
      
      func tail2()->Bool
      {
         // Save end of string matched by block:
         
         capture.s = haystack[ saveStart..<cursor ]
         
         // Undo consumption and match the tail portion:
         
         cursor = saveStart
         return tailCopy()
         
      } // tail2
      
      return onePat( block:block, tail2 )
   } // onePat
   
   
   //---------------------------------------------------------------------
   
   /**
   nTomPat(n:m:\_: )->Bool --
   Matches between n and m occurrence of a pattern. Eager match.
   
   - parameter n:Int; Minimum number of block patterns to match.
   - parameter m:Int; Maximum number of block patterns to match.
   - parameter block:( ( )->Bool )->Bool; Closure containing the block of pattern matching
         code to repeat n to m times.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nTomPat( n:n, m:m, block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
         Examples:
````
         // This matches between two and three copies
         // of a string consisting of any amount of
         // whitespace followed by a single "a" character.

            nTomPat( n:2, m:3,
                block:
                {
                     zeroOrMoreWS(){
                        c( "a" ){
                          .
                          .
                          .
                     }...}
         
         // Here's the same example using a separate function:
         
           func separateFunc( _ tail:PatClosure )->Bool
           {
              zeroOrMoreWS(){
              c( "a" )
           }
             ...
         
          nTomPat( n:2, m:3, separateFunc ){
             trailing closure for nTomPat...
          }...}
````
   */
        
   public final func nTomPat
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let blockCopy  = block

      let saveStart  = cursor
      let saveEnd    = endStr
      
         // This tests i copies of the
         // block pattern chained together.
         
         func testPat( _ i:Int ) -> Bool
         {
            // See if we need to run the tail closure:
            
            if i == 0 {return true}
            
            // Running a block closure
            // in the list of up to m nodes.

            return
               blockCopy(
                  {
                     testPat( i &- 1 )
                  }
               )
         } // testBlock
         
         // This function tests i copies of the
         // block chained together, followed by
         // a test of the tail pattern. It also
         // captures the matched text before calling
         // the tail.
         
         func runBlock( _ i:Int ) -> Bool
         {
            // See if we need to run the tail closure:
            
            if i == 0
            {
               return tailGate( tail )
            }
            
            // Running a block closure
            // in the list of up to i nodes.
            
            return blockCopy( {runBlock( i &- 1 )} )
         } // runBlock
         
         
         
      // Check for at least n matches:
      
      if !testPat( n ) {return false}
      
      // Now count how many blocks we can
      // match up to m copies:
      
      var count = n
      for j in n..<m
      {
         cursor = saveStart
         if !testPat( count &+ 1 ) {break}
         count &+= 1
      }
      
      // Okay, we've eagerly matched "count" copies
      // of the block pattern. Now work backwards as
      // long as the tail doesn't succeed:
      
      while count >= n
      {
         cursor = saveStart
         if runBlock( count ) {return true}
         count &-= 1
      }
      
      // Drop down here if no success in n...m runs:
      
      cursor = saveStart
      endStr = saveEnd
      return false
      
   } // end nTomPat (eager)
   
   
   /**
   nTomPat_lazy(n:m:\_: )->Bool --
   Matches between n and m occurrence of a pattern. Lazy match.
   
   - parameter capture :Substring; Store captured string here. (overloaded code)
   - parameter n:Int; Minimum number of block patterns to match.
   - parameter m:Int; Maximum number of block patterns to match.
   - parameter block:( ( )->Bool )->Bool; Closure containing the block of pattern matching
         code to repeat n to m times.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nTomPat_lazy( n:n, m:m, block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
         Examples:

   */
        
   public final func nTomPat_lazy  // Lazy version
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let blockCopy  = block

      let saveStart  = cursor
      let saveEnd    = endStr
      
         // This tests i copies of the
         // block pattern chained together.
         
         func testPat( _ i:Int ) -> Bool
         {
            // See if we need to run the tail closure:
            
            if i == 0 {return true}
            
            // Running a block closure
            // in the list of up to m nodes.

            return
               blockCopy(
                  {
                     testPat( i &- 1 )
                  }
               )
         } // testBlock
         
         // This function tests i copies of the
         // block chained together, followed by
         // a test of the tail pattern. It also
         // captures the matched text before calling
         // the tail.
         
         func runBlock( _ i:Int ) -> Bool
         {
            // See if we need to run the tail closure:
            
            if i == 0
            {
               return tailGate( tail )
            }
            
            // Running a block closure
            // in the list of up to i nodes.
            
            return blockCopy( {runBlock( i &- 1 )} )
         } // runBlock
         
         
      // Special case for n=0, m=0:
      
      if m == 0 && n == 0
      {
         return tailGate(tail)
      }
      // Check for at least n matches:
      
      if !testPat( n )
      {
         cursor = saveStart
         endStr = saveEnd
         return false
      }
      
      // Special case: if n == m then just
      // need to call tail
      
      if n == m
      {
         return tailGate(tail)
      }
      
      // Okay, we've lazily matched n copies
      // of the block pattern. Now work forward as
      // long as the tail succeeds:

      var count  = n
      var result = true
      while count <= m
      {
         cursor = saveStart
         result = testPat( count )
         if !result
         {
            cursor = saveStart
            return false
         }
         
         // If the pattern succeeds with count
         // copies, try matching with the tail:
         
            cursor = saveStart
            result = runBlock( count )
         if result {break}
         count &+= 1
      }
      
      // If result is true, we've matched m copies
      // of the pattern (and tail is also true):
      
      if result {return true}
      
      // If the last call to runBlock returned false,
      // then we've matched at least n, but less than
      // m, copies of the pattern. Back up one position
      // and do the match again. Note that count-1
      // could be n at this point. In any case,
      // the following call always succeeds.

      cursor = saveStart
      result = runBlock( count &- 1 )
      return result
      
   } // nTomPat_lazy
            
   /**
   nTomPat_peek(n:m:\_: )->Bool --
   Matches between n and m occurrence of a pattern. Eager because peeking.
   
    - parameter n:Int; Minimum number of block patterns to match.
    - parameter m:Int; Maximum number of block patterns to match.
    - parameter block:( ( )->Bool )->Bool; Closure containing the block of pattern matching
         code to repeat n to m times.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nTomPat_peek( n:n, m:m, block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Uses a lazy algorithm, as that is faster. Effectively peeking n to m characters
         corresponds to "peek for at least n copies."

   */
   
   public final func nTomPat_peek
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {

      let blockCopy  = block

      let saveStart  = cursor
      let saveEnd    = endStr
      
         // This tests i copies of the
         // block pattern chained together.
         
         func testPat( _ i:Int ) -> Bool
         {
            // See if we need to run the tail closure:
            
            if i == 0 {return true}
            
            // Running a block closure
            // in the list of up to m nodes.

            return
               blockCopy(
                  {
                     testPat( i &- 1 )
                  }
               )
         } // testBlock
         
         // This function tests i copies of the
         // block chained together, followed by
         // a test of the tail pattern. It also
         // captures the matched text before calling
         // the tail.
         
         func runBlock( _ i:Int ) -> Bool
         {
            // See if we need to run the tail closure;
            // Peeking requires resetting cursor.
            // Grab captured text before resetting cursor.
            
            if i == 0
            {
               cursor = saveStart
               return tailGate( tail )
            }
            
            // Running a block closure
            // in the list of up to i nodes.
            
            return blockCopy( {runBlock( i &- 1 )} )
         } // runBlock
         
         
         
      // Check for at least n matches:
      
      if !testPat( n ) {return false}
      
      // Now count how many blocks we can
      // match up to m copies:
      
      var count = n
      for j in n..<m
      {
         cursor = saveStart
         if !testPat( count &+ 1 ) {break}
         count &+= 1
      }
      
      // Okay, we've eagerly matched "count" copies
      // of the block pattern. Now work backwards as
      // long as the tail doesn't succeed:
      
      while count >= n
      {
         cursor = saveStart
         if runBlock( count ) {return true}
         count &-= 1
      }
      
      // Drop down here if no success in n...m runs:
      
      cursor = saveStart
      endStr = saveEnd
      return false
   } // nTomPat_peek
    
   /**
   nTomPat(n:m:capture:\_: )->Bool --
   Matches between n and m occurrence of a pattern. Eager match.
   
   - parameter n:Int; Minimum number of block patterns to match.
   - parameter m:Int; Maximum number of block patterns to match.
   - parameter block:( ( )->Bool )->Bool; Closure containing the block of pattern matching
         code to repeat n to m times.
   - parameter capture :Substring; Store captured string here. (overloaded code)
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nTomPat( n:n, m:m, block:{block closure}   ){ additional pattern matching functions }
   - note: howAggressive (.eager or .lazy) determines how this function matches multiple items.
         .eager matches as many copies of the pattern as possible (up to m) and then backtracks
         down to n copies of the trailing closures fail. .lazy matches only n copies, and then
         matches additional copies (up to m) as backtracking occurs.
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
         Examples:
   */
   
   public final func nTomPat
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let blockCopy  = block

      let saveStart  = cursor
      let saveEnd    = endStr
      
         // This tests i copies of the
         // block pattern chained together.
         
         func testPat( _ i:Int ) -> Bool
         {
            // See if we need to run the tail closure:
            
            if i == 0 {return true}
            
            // Running a block closure
            // in the list of up to m nodes.

            return
               blockCopy(
                  {
                     testPat( i &- 1 )
                  }
               )
         } // testBlock
         
         // This function tests i copies of the
         // block chained together, followed by
         // a test of the tail pattern. It also
         // captures the matched text before calling
         // the tail.
         
         func runBlock( _ i:Int ) -> Bool
         {
            // See if we need to run the tail closure:
            
            if i == 0
            {
               // Save capture data prior to tail:
               
               capture.s = haystack[ saveStart..<cursor ]
               return tailGate( tail )
            }
            
            // Running a block closure
            // in the list of up to i nodes.
            
            return blockCopy( {runBlock( i &- 1 )} )
         } // runBlock
         
         
         
      // Check for at least n matches:
      
      if !testPat( n ) {return false}

      // Now count how many blocks we can
      // match up to m copies:
      
      var count = n
      for j in n..<m
      {
         cursor = saveStart
         if !testPat( count &+ 1 ) {break}
         count &+= 1
      }
      
      // Okay, we've eagerly matched "count" copies
      // of the block pattern. Now work backwards as
      // long as the tail doesn't succeed:
      
      while count >= n
      {
         cursor = saveStart
         if runBlock( count )
         {
            return true
         }
         count &-= 1
      }
      
      // Drop down here if no success in n...m runs:
      
      cursor = saveStart
      endStr = saveEnd
      return false
      
   } // end nTomPat

     
    
   /**
   nTomPat_lazy(n:m:capture:\_: )->Bool --
   Matches between n and m occurrence of a pattern. Lazy match.
   
   - parameter n:Int; Minimum number of block patterns to match.
   - parameter m:Int; Maximum number of block patterns to match.
   - parameter block:( ( )->Bool )->Bool; Closure containing the block of pattern matching
         code to repeat n to m times.
   - parameter capture :Substring; Store captured string here. (overloaded code)
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nTomPat( n:n, m:m, block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
         Examples:
   */
   
   public final func nTomPat_lazy
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let blockCopy  = block

      let saveStart  = cursor
      let saveEnd    = endStr
      
         // This tests i copies of the
         // block pattern chained together.
         
         func testPat( _ i:Int ) -> Bool
         {
            // See if we need to run the tail closure:
            
            if i == 0 {return true}
            
            // Running a block closure
            // in the list of up to m nodes.

            return
               blockCopy(
                  {
                     testPat( i &- 1 )
                  }
               )
         } // testBlock
         
         // This function tests i copies of the
         // block chained together, followed by
         // a test of the tail pattern. It also
         // captures the matched text before calling
         // the tail.
         
         func runBlock( _ i:Int ) -> Bool
         {
            // See if we need to run the tail closure:
            
            if i == 0
            {
               capture.s = haystack[ saveStart..<cursor ]
               return tailGate( tail )
            }
            
            // Running a block closure
            // in the list of up to i nodes.
            
            return blockCopy( {runBlock( i &- 1 )} )
         } // runBlock
         
         
      // Special case for n=0, m=0:
      
      if m == 0 && n == 0
      {
         return tailGate(tail)
      }
      // Check for at least n matches:
      
      if !testPat( n )
      {
         cursor = saveStart
         endStr = saveEnd
         return false
      }
      
      // Special case: if n == m then just
      // need to call tail
      
      if n == m
      {
         return tailGate(tail)
      }
      
      // Okay, we've lazily matched n copies
      // of the block pattern. Now work forward as
      // long as the tail succeeds:

      var count  = n
      var result = true
      while count <= m
      {
         cursor = saveStart
         result = testPat( count )
         if !result
         {
            cursor = saveStart
            return false
         }
         
         // If the pattern succeeds with count
         // copies, try matching with the tail:
         
            cursor = saveStart
            result = runBlock( count )
         if result {break}
         count &+= 1
      }
      
      // If result is true, we've matched m copies
      // of the pattern (and tail is also true):
      
      if result {return true}
      
      // If the last call to runBlock returned false,
      // then we've matched at least n, but less than
      // m, copies of the pattern. Back up one position
      // and do the match again. Note that count-1
      // could be n at this point. In any case,
      // the following call always succeeds.

      cursor = saveStart
      result = runBlock( count &- 1 )
      return result
   } // nTomPat_lazy (capturing)

   
   
            
   /**
   nTomPat_peek(n:m:block:capture:\_: )->Bool --
   Matches between n and m occurrence of a pattern.
   
   - parameter n:Int; Minimum number of block patterns to match.
   - parameter m:Int; Maximum number of block patterns to match.
   - parameter block:( ( )->Bool )->Bool; Closure containing the block of pattern matching
         code to repeat n to m times.
   - parameter capture :Substring; Store captured string here. (overloaded code)
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nTomPat_peek( n:n, m:m, block:{block closure}, capture:capture  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Because of capture semantics, this uses an eager match (which is slower than lazy).

   */
   
   public final func nTomPat_peek   // Eager version
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let blockCopy  = block

      let saveStart  = cursor
      let saveEnd    = endStr
      
         // This tests i copies of the
         // block pattern chained together.
         
         func testPat( _ i:Int ) -> Bool
         {
            // See if we need to run the tail closure:
            
            if i == 0 {return true}
            
            // Running a block closure
            // in the list of up to m nodes.

            return
               blockCopy(
                  {
                     testPat( i &- 1 )
                  }
               )
         } // testBlock
         
         // This function tests i copies of the
         // block chained together, followed by
         // a test of the tail pattern. It also
         // captures the matched text before calling
         // the tail.
         
         func runBlock( _ i:Int ) -> Bool
         {
            // See if we need to run the tail closure;
            // Peeking requires resetting cursor.
            // Grab captured text before resetting cursor.
            
            if i == 0
            {
               capture.s = haystack[ saveStart..<cursor ]
               cursor = saveStart
               return tailGate( tail )
            }
            
            // Running a block closure
            // in the list of up to i nodes.
            
            return blockCopy( {runBlock( i &- 1 )} )
         } // runBlock
         
         
         
      // Check for at least n matches:
      
      if !testPat( n ) {return false}
      
      // Now count how many blocks we can
      // match up to m copies:
      
      var count = n
      for j in n..<m
      {
         cursor = saveStart
         if !testPat( count &+ 1 ) {break}
         count &+= 1
      }
      
      // Okay, we've eagerly matched "count" copies
      // of the block pattern. Now work backwards as
      // long as the tail doesn't succeed:
      
      while count >= n
      {
         cursor = saveStart
         if runBlock( count ) {return true}
         count &-= 1
      }
      
      // Drop down here if no success in n...m runs:
      
      cursor = saveStart
      endStr = saveEnd
      return false
   } // end nTomPat_peek (capturing)

   
   //-------------------------------------------------------------------------
   
   /**
   zeroOrOnePat(block:\_: )->Bool --
   Matches zero or one occurrences of a pattern (that is, this makes the pattern optional).
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrOnePat( block:{block closure}  ){ additional pattern matching functions }
   - note: howAggressive (.eager or .lazy) determines how this function matches multiple items.
         .eager (the default) matches as many copies of the pattern as possible (up to m) and then
         backtracks down to n copies of the trailing closures fail. .lazy matches only n copies, and then
         matches additional copies (up to m) as backtracking occurs.
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOnePat
   (
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat(
                  n:0,
                  m:1,
                  block          :block,
                  tail
             )
   } // end zeroOrOnePat
   
   /**
   zeroOrOnePat_lazy(block:\_: )->Bool --
   Matches zero or one occurrences of a pattern (that is, this makes the pattern optional). Lazy evaluation.
   
   - parameter capture:Substring; For overloaded version, capture string here.
   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrOnePat_lazy( block:{block closure}  ){ additional pattern matching functions }
   - note: howAggressive (.eager or .lazy) determines how this function matches multiple items.
         .eager (the default) matches as many copies of the pattern as possible (up to m) and then
         backtracks down to n copies of the trailing closures fail. .lazy matches only n copies, and then
         matches additional copies (up to m) as backtracking occurs.
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOnePat_lazy
   (
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_lazy(
                  n:0,
                  m:1,
                  block          :block,
                  tail
             )
   } // end zeroOrOnePat_lazy
   
   /**
   zeroOrOnePat_lazy(block:capture:\_: )->Bool --
   Matches zero or one occurrences of a pattern (that is, this makes the pattern optional). Lazy evaluation.
   
   - parameter capture:Substring; For overloaded version, capture string here.
   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrOnePat_lazy( block:{block closure}, capture:capture  ){ additional pattern matching functions }
   - note: howAggressive (.eager or .lazy) determines how this function matches multiple items.
         .eager (the default) matches as many copies of the pattern as possible (up to m) and then
         backtracks down to n copies of the trailing closures fail. .lazy matches only n copies, and then
         matches additional copies (up to m) as backtracking occurs.
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOnePat_lazy
   (
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_lazy(
                  n:0,
                  m:1,
                  block          :block,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOnePat_lazy
  
   /**
   zeroOrOnePat_peek(block:\_: )->Bool --
   Matches zero or one occurrences of a pattern (that is, this makes the pattern optional).
   Does not consume matched characters.
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrOnePat( block:{block closure}  ){ additional pattern matching functions }
   - note: howAggressive (.eager or .lazy) determines how this function matches multiple items.
         .eager (the default) matches as many copies of the pattern as possible (up to m) and then
         backtracks down to n copies of the trailing closures fail. .lazy matches only n copies, and then
         matches additional copies (up to m) as backtracking occurs.
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat_peek for more details as this function is just a call to
         nTomPat with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOnePat_peek
   (
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_peek(
                  n:0,
                  m:1,
                  block          :block,
                  tail
             )
   } // end zeroOrOnePat_peek
   
   
   /**
   zeroOrOnePat(block:capture:\_: )->Bool --
   Matches zero or one occurrences of a pattern (that is, this makes the pattern optional).
   Captures matched characters.
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:Substring; For overloaded version, capture string here.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrOnePat( block:{block closure}  ){ additional pattern matching functions }
   - note: howAggressive (.eager or .lazy) determines how this function matches multiple items.
         .eager (the default) matches as many copies of the pattern as possible (up to m) and then
         backtracks down to n copies of the trailing closures fail. .lazy matches only n copies, and then
         matches additional copies (up to m) as backtracking occurs.
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOnePat
   (
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat(
                  n:0,
                  m:1,
                  block          :block,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOnePat
   
   
   /**
   zeroOrOnePat_peek(block:capture:\_: )->Bool --
   Matches zero or one occurrences of a pattern (that is, this makes the pattern optional).
   Captures matched characters. Does not consume characters.
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:Substring; For overloaded version, capture string here.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrOnePat( block:{block closure}  ){ additional pattern matching functions }
   - note: howAggressive (.eager or .lazy) determines how this function matches multiple items.
         .eager (the default) matches as many copies of the pattern as possible (up to m) and then
         backtracks down to n copies of the trailing closures fail. .lazy matches only n copies, and then
         matches additional copies (up to m) as backtracking occurs.
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=0 and m=1.
   */
   
   @inline( __always )
   public final func zeroOrOnePat_peek
   (
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_peek(
                  n:0,
                  m:1,
                  block          :block,
                  capture        :capture,
                  tail
             )
   } // end zeroOrOnePat_peek
   


   //------------------------------------------------------------------------
   
   /**
   zeroOrMorePat(block:\_: )->Bool --
   Matches zero or more occurrences of a pattern.
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrMorePat( howAggressive:ha, block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMorePat
   (
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat(
                  n              :0,
                  m              :Int.max,
                  block          :block,
                  tail
             )
   } // end zeroOrMorePat
   
   /**
   zeroOrMorePat_lazy(block:\_: )->Bool --
   Matches zero or more occurrences of a pattern. Lazy matching.
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrMorePat_lazy( block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMorePat_lazy
   (
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_lazy(
                  n              :0,
                  m              :Int.max,
                  block          :block,
                  tail
             )
   } // end zeroOrMorePat_lazy
   
   
   /**
   zeroOrMorePat_peek(block:\_: )->Bool --
   Matches zero or more occurrences of a pattern. Does not consume matched characters.
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrMorePat_peek( block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat_peek for more details as this function is just a call to
         nTomPat with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMorePat_peek
   (
      block          :(PatClosure)->Bool,
       _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_peek(
                  n              :0,
                  m              :Int.max,
                  block          :block,
                  tail
             )
   } // end zeroOrMorePat_peek
   
   
   /**
   zeroOrMorePat(block:capture:\_: )->Bool --
   Matches zero or more occurrences of a pattern. Captures matched text.
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:Substring; (overloaded version) Places capture string here.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrMorePat( howAggressive:ha, block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMorePat
   (
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat(
                  n              :0,
                  m              :Int.max,
                  block          :block,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMorePat

   
   /**
   zeroOrMorePat_lazy(block:capture:\_: )->Bool --
   Matches zero or more occurrences of a pattern. Captures matched text. Lazy matching.
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:Substring; (overloaded version) Places capture string here.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrMorePat_lazy( block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=0 and m=Int.max.
   */
   
   @inline( __always )
   public final func zeroOrMorePat_lazy
   (
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_lazy(
                  n              :0,
                  m              :Int.max,
                  block          :block,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMorePat_lazy

   
   /**
   zeroOrMorePat_peek(block:capture:\_: )->Bool --
   Matches zero or more occurrences of a pattern. Does not consume matched characters.
   Captures matched text.
   
   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:Substring; (overloaded version) Places capture string here.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrMorePat_peek( block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat_peek for more details as this function is just a call to
         nTomPat with n=0 and m=Int.max.
   */


   @inline( __always )
   public final func zeroOrMorePat_peek
   (
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_peek(
                  n              :0,
                  m              :Int.max,
                  block          :block,
                  capture        :capture,
                  tail
             )
   } // end zeroOrMorePat_peek




   //----------------------------------------------------------------------
   
   /**
   oneOrMorePat( block:\_: )->Bool --
   Matches one or more occurrences of a pattern.

   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  oneOrMorePat( howAggressive:ha, block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMorePat
   (
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat(
                  n              :1,
                  m              :Int.max,
                  block          :block,
                  tail
             )
   } // end oneOrMorePat
   
   
   /**
   oneOrMorePat_lazy( block:\_: )->Bool --
   Matches one or more occurrences of a pattern. Lazy matching.

   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  oneOrMorePat_lazy(  block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMorePat_lazy
   (
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_lazy(
                  n              :1,
                  m              :Int.max,
                  block          :block,
                  tail
             )
   } // end oneOrMorePat_lazy
   
   
   
   
   /**
   oneOrMorePat_peek( block:\_: )->Bool --
   Matches one or more occurrences of a pattern. Does not consume matched chars..

   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  oneOrMorePat_peek((  block:{block closure}   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMorePat_peek
   (
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_peek(
                  n              :1,
                  m              :Int.max,
                  block          :block,
                  tail
             )
   } // end peekOneOrMorePat_peek(
   
   // Capturing version:
  
   /**
   oneOrMorePat( block:capture:\_: )->Bool --
   Matches one or more occurrences of a pattern. Captures matched text.

   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  oneOrMorePat( block:{block closure}, capture:capture  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMorePat
   (
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat(
                  n              :1,
                  m              :Int.max,
                  block          :block,
                  capture        :capture,
                  tail
             )
   } // end oneOrMorePat
  
   /**
   oneOrMorePat_lazy( block:capture:\_: )->Bool --
   Matches one or more occurrences of a pattern. Lazy matching. Captures matched text.

   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:Substring; (overloaded version) Places captured string here.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  oneOrMorePat_lazy( block:{block closure}, capture:capture  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMorePat_lazy
   (
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_lazy(
                  n              :1,
                  m              :Int.max,
                  block          :block,
                  capture        :capture,
                  tail
             )
   } // end oneOrMorePat_lazy
   
   
    /**
   oneOrMorePat_peek( block:capture:\_: )->Bool --
   Matches one or more occurrences of a pattern. Does not consume matched chars.
   Captures matched chars.

   - parameter block:( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail:( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  oneOrMorePat_peek((  block:{block closure}, capture:capture   ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func oneOrMorePat_peek
   (
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_peek(
                  n              :1,
                  m              :Int.max,
                  block          :block,
                  capture        :capture,
                  tail
             )
   } // end oneOrMorePat_peek
   

   //--------------------------------------------------------------------------
   
   
   /**
   nPat(n:block:\_: )->Bool --
   Matches n occurrences of a pattern.
   
   - parameter n: Int; Number of copies to match.
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nPat( n:n, block:{block closure}  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func nPat
   (
      n              :Int,
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_lazy(
                  n              :n,
                  m              :n,
                  block          :block,
                  tail
             )
   } // end nPat
   

   
   /**
   nPat_peek(n:block:\_: )->Bool --
   Matches n occurrences of a pattern. Does not consume matched text.
   
   - parameter n: Int; Number of copies to match.
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nPat_peek( n:n, block:{block closure}  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func nPat_peek
   (
      n              :Int,
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_peek(
                  n              :n,
                  m              :n,
                  block          :block,
                  tail
             )
   } // end nPat_peek

   
   // Capturing version:
  
   /**
   nPat(n:block:capture:\_: )->Bool --
   Matches n occurrences of a pattern. Captures matched text.
   
   - parameter n: Int; Number of copies to match.
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:Substring; Places captured string here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nPat( n:n, block:{block closure}, capture:capture  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func nPat
   (
      n              :Int,
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat(
                  n              :n,
                  m              :n,
                  block          :block,
                  capture        :capture,
                  tail
             )
   } // end nPat

   
   
   /**
   nPat_peek(n:block:capture:\_: )->Bool --
   Matches n occurrences of a pattern. Does not consume matched text.
   
   - parameter n: Int; Number of copies to match.
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nPat_peek( n:n, block:{block closure}, capture:capture:  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat for more details as this function is just a call to
         nTomPat with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func nPat_peek
   (
      n              :Int,
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_peek(
                  n              :n,
                  m              :n,
                  block          :block,
                  capture        :capture,
                  tail
             )
   } // end nPat_peek



   //-------------------------------------------------------------------------
   //
   // Fast versions that don't support backtracking:
   
   /**
   nTomPat_fast(n:m:block:\_: )->Bool --
   Fast version of nTomPat that doesn't support backtracking. It just tries to match the
   pattern n...m times in a row (no backtracking across patterns) and then tries to match
   the tail closure. Much faster as no backtracking occurs.
   
   - parameter n: Int; Minimum number of copies to match.
   - parameter m: Int; Maximum number of copies to match.
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nTomPat_fast( n:n, m:m, block:{block closure}  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: There is no lazy version of this (which would only match n copies, as backtracking
         doesn't happen). Just use nPat_fast if you want those semantics.
   */
           
   public final func nTomPat_fast
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let blockCopy  = block

      let saveStart  = cursor
      let saveEnd    = endStr
         
      
      // Ensure we can match at least n copies
      // of the pattern:
      
      for _ in 0..<n
      {
         if !block{true}
         {
            return false
         }
      }
      
      // Eagerly match up to m copies:
      
      for _ in (n&+1)...m
      {
         if !block{true}
         {
            break
         }
      }
      
      // May have matched up to m copies at this point.
      // As we've already matched n, we're in a success state.
      // So check the trailing closure:
      
      if( tailGate(tail) )
      {
         return true
      }
         
      // Drop down here if no success in n...m runs:
      
      cursor = saveStart
      endStr = saveEnd
      return false
      
   } // end nTomPat_fast
   
   /**
   nTomPat_fast(n:m:block:capture:\_: )->Bool --
   Fast version of nTomPat that doesn't support backtracking. It just tries to match the
   pattern n...m times in a row (no backtracking across patterns) and then tries to match
   the tail closure. Much faster as no backtracking occurs. Captures matched text.
   
   - parameter n: Int; Minimum number of copies to match.
   - parameter m: Int; Maximum number of copies to match.
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:RefSubstring; Matched text goes here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nTomPat_fast( n:n, m:m, block:{block closure}, capture:rs  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: There is no lazy version of this (which would only match n copies, as backtracking
         doesn't happen). Just use nPat_fast if you want those semantics.
   */
           
   public final func nTomPat_fast
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      let blockCopy  = block

      let saveStart  = cursor
      let saveEnd    = endStr
         
      
      // Ensure we can match at least n copies
      // of the pattern:
      
      for _ in 0..<n
      {
         if !block{true}
         {
            return false
         }
      }
      
      // Eagerly match up to m copies:
      
      for _ in (n&+1)...m
      {
         if !block{true}
         {
            break
         }
      }
      
      // Capture matched text:
      
      capture.s = haystack[ saveStart..<cursor ]
      
      // May have matched up to m copies at this point.
      // As we've already matched n, we're in a success state.
      // So check the trailing closure:
      
      if( tailGate(tail) )
      {
         return true
      }
         
      // Drop down here if no success in n...m runs:
      
      cursor = saveStart
      endStr = saveEnd
      return false
      
   } // end nTomPat_fast
   

   /**
   zeroOrOnePat_fast(block:\_: )->Bool --
   Fast version of zeroOrOnePat that doesn't support backtracking. It just tries to match the
   pattern n...m times in a row (no backtracking across patterns) and then tries to match
   the tail closure. Much faster as no backtracking occurs.
   
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrOnePat_fast( block:{block closure}  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   */
       
   @inline( __always )
   public final func zeroOrOne_fast
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomPat_fast( n:0, m:1, block:block, tail )
   } // end zeroOrOnePat_fast
   


   /**
   zeroOrOnePat_fast(block:capture:\_: )->Bool -- Capturing version.
   Fast version of zeroOrOnePat that doesn't support backtracking. It just tries to match the
   pattern n...m times in a row (no backtracking across patterns) and then tries to match
   the tail closure. Much faster as no backtracking occurs.
   Captures matched text.
   
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:RefSubstring; Matched text goes here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrOnePat_fast( block:{block closure}, capture:rs ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   */
       
   @inline( __always )
   public final func zeroOrOne_fast
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomPat_fast( n:0, m:1, block:block, capture:capture, tail )
   } // end zeroOrOnePat_fast
   


   /**
   zeroOrMorePat_fast(block:\_: )->Bool --
   Fast version of zeroOrMorePat that doesn't support backtracking. It just tries to match the
   pattern n...m times in a row (no backtracking across patterns) and then tries to match
   the tail closure. Much faster as no backtracking occurs.
   
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrMorePat_fast( block:{block closure}  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   */
       
   @inline( __always )
   public final func zeroOrMorePat_fast
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomPat_fast( n:0, m:Int.max, block:block, tail )
   } // end zeroOrMorePat_fast
   
   /**
   zeroOrMorePat_fast(block:capture:\_: )->Bool -- Capturing version.
   Fast version of zeroOrMorePat that doesn't support backtracking. It just tries to match the
   pattern n...m times in a row (no backtracking across patterns) and then tries to match
   the tail closure. Much faster as no backtracking occurs.
   
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:RefSubstring; Matched text goes here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  zeroOrMorePat_fast( block:{block closure}, capture:rs  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   */
       
   @inline( __always )
   public final func zeroOrMorePat_fast
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomPat_fast( n:0, m:Int.max, block:block, capture:capture, tail )
   } // end zeroOrMorePat_fast
   
   /**
   oneOrMorePat_fast(block:\_: )->Bool --
   Fast version of oneOrMorePat that doesn't support backtracking. It just tries to match the
   pattern n...m times in a row (no backtracking across patterns) and then tries to match
   the tail closure. Much faster as no backtracking occurs.
   
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  oneOrMorePat_fast( block:{block closure}  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   */
       
   @inline( __always )
   public final func oneOrMorePat_fast
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomPat_fast( n:1, m:Int.max, block:block, tail )
   } // end oneOrMorePat_fast
   
   
   /**
   oneOrMorePat_fast(block:capture:\_: )->Bool -- Capturing version.
   Fast version of oneOrMorePat that doesn't support backtracking. It just tries to match the
   pattern n...m times in a row (no backtracking across patterns) and then tries to match
   the tail closure. Much faster as no backtracking occurs.
   
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:RefSubstring; Matched text goes here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  oneOrMorePat_fast( block:{block closure}, capture:rs  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   */
       
   @inline( __always )
   public final func oneOrMorePat_fast
   (
      n              :Int,
      m              :Int,
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return
         nTomPat_fast( n:1, m:Int.max, block:block, capture:capture, tail )
   } // end oneOrMorePat_fast
   

   /**
   nPat_fast(n:block:\_: )->Bool --
   Matches n occurrences of a pattern. Fast version that does not support backtracking.
   
   - parameter n: Int; Number of copies to match.
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nPat_fast( n:n, block:{block closure}  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat_fast for more details as this function is just a call to
         nTomPat with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func nPat_fast
   (
      n              :Int,
      block          :(PatClosure)->Bool,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_lazy(
                  n              :n,
                  m              :n,
                  block          :block,
                  tail
             )
   } // end nPat_fast
   
   /**
   nPat_fast(n:block:capture:\_: )->Bool -- Capturing version.
   Matches n occurrences of a pattern. Fast version that does not support backtracking.
   
   - parameter n: Int; Number of copies to match.
   - parameter block: ( ( )->Bool )->Bool; Closure containing the optional block of pattern matching code.
   - parameter capture:RefSubstring; Matched text goes here.
   - parameter tail: ( ( )->Bool )->Bool; Trailing closure containing additional matching functions.
               This gets passed to block as its trailing closure
   - returns: Bool (result from execution of block and trailing closure)
   - Author: Randall Hyde
   - Complexity: Worst case: O(2^n), depending on the block and tail closures.
   - Usage:  nPat_fast( n:n, block:{block closure}  ){ additional pattern matching functions }
   - note: The pattern to match is passed as an argument. This could either be a literal closure appearing
         as the block argument, or the name of a function of type: (PatClosure)->Bool.
         Generally, a separate function is a good idea if the block isn't short.
   - note: Also see nTomPat_fast for more details as this function is just a call to
         nTomPat with n=1 and m=Int.max.
   */
   
   @inline( __always )
   public final func nPat_fast
   (
      n              :Int,
      block          :(PatClosure)->Bool,
      capture        :RefSubstring,
      _ tail         :PatClosure = {true}
   )->Bool
   {
      return nTomPat_lazy(
                  n              :n,
                  m              :n,
                  block          :block,
                  capture        :capture,
                  tail
             )
   } // end nPat_fast
   
   
   //=========================================================================
   
   /**
    notAhead(pat:_:) -> Bool  --
    Negative look-ahead: succeeds iff `pat` does **not** match at the current cursor.

    - parameter pat: Pattern to check.
    - parameter tail: Trailing closure containing additional matching functions.
    - returns: Bool (result from execution of trailing closure)
    - Author: Randall Hyde
    - Complexity: O(n) before tail.
    - Usage:  notAhead(pat:_:)  { additional pattern matching functions }
    */

   @inline(__always)
   public final func notAhead(
      pat    : (PatClosure) -> Bool,
      _ tail : PatClosure = { true }
   ) -> Bool
   {
      let save = cursor
      let hit  = pat { return true }        // try the subpattern
      cursor   = save                       // restore (peek)
      if hit { return false }               // found => negative look-ahead fails
      return tailGate(tail)
   }


   
} // extension Pattern

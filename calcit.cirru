
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |combinators
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'combinators.main/main!) (:mode :native) (:reload-fn 'combinators.main/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ []
      :type-slots $ {}
  :files $ {}
    'combinators.core $ %{} 'FileEntry
      :defs $ {}
        'Ap $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defmacro Ap (x y & xs)
            if (empty? xs)
              quasiquote $ let
                  f# ~x
                  arg# ~y
                if (fn? f#) (f# arg#) ([] f# arg#)
              .fold xs
                quasiquote $ Ap ~x ~y
                fn (acc next-arg)
                  quasiquote $ Ap ~acc ~next-arg
          :examples $ []
          :schema $ quote $ Macro (Expr X) (Expr Y) (& Syntax)
            -> $ Expr Dynamic
            :generics X Y
          :tests $ []
            %{} 'TestEntry (:name |identity)
              :code $ quote $ assert= 'x (Ap I 'x)
            %{} 'TestEntry (:name |s-k-k)
              :code $ quote $ assert= 'x (Ap S K K 'x)
            %{} 'TestEntry (:name |symbolic-variadic)
              :code $ quote $ do
                let
                    nested $ [] ([] 'f 'a) 'b
                    symbolic-head $ fn (_input)
                      fn-type $ Fn Symbol $ -> Symbol
                      , 'f
                  assert= nested $ Ap 'f 'a 'b
                  assert= nested $ Ap symbolic-head 'unused 'a 'b
        'B $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def B
            fn (x)
              fn (y)
                fn (z)
                  Ap x $ Ap y z
          :examples $ []
          :schema $ quote $ Fn X
            -> $ Fn Y $ ->
              Fn Z $ -> Dynamic
            :generics X Y Z
            :open :reflect
          :tests $ [] $ %{} 'TestEntry (:name |composition)
            :code $ quote $ do
              assert= 3 $ Ap B inc inc 1
              assert= 7 $ Ap B inc
                fn (n) (* n 2)
                , 3
              assert=
                [] 'f $ [] 'g 'x
                Ap B 'f 'g 'x
        'C $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def C
            fn (x)
              fn (y)
                fn (z) (Ap x z y)
          :examples $ []
          :schema $ quote $ Fn X
            -> $ Fn Y $ ->
              Fn Z $ -> Dynamic
            :generics X Y Z
            :open :reflect
        'I $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def I
            fn (x) x
          :examples $ []
          :schema $ quote $ Fn T (-> T) (:generics T)
        'K $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def K
            fn (x)
              fn (y) x
          :examples $ []
          :schema $ quote $ Fn T
            -> $ Fn U $ -> T
            :generics T U
        'S $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def S
            fn (f)
              fn (g)
                fn (x)
                  Ap f x $ Ap g x
          :examples $ []
          :schema $ quote $ Fn X
            -> $ Fn Y $ ->
              Fn Z $ -> Dynamic
            :generics X Y Z
            :open :reflect
          :tests $ [] $ %{} 'TestEntry (:name |application)
            :code $ quote $ do
              assert=
                [] ([] 'f 'x) ([] 'g 'x)
                Ap S 'f 'g 'x
              assert= 7 $ Ap S
                fn (a)
                  fn (b) (+ a b)
                , inc 3
        'Term $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum Term (:var Symbol) (:i) (:k) (:s) (:b) (:c) (:w) (:app Term Term)
          :examples $ []
          :schema $ quote EnumDef
        'W $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def W
            fn (x)
              fn (y) (Ap x y y)
          :examples $ []
          :schema $ quote $ Fn X
            -> $ Fn Y $ -> Dynamic
            :generics X Y
            :open :reflect
        'Y $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def Y
            fn (f)
              fn (x)
                Ap
                  Ap f $ Y f
                  , x
          :examples $ []
          :schema $ quote $ Fn F
            -> $ Fn X $ -> Dynamic
            :generics F X
            :open :reflect
          :tests $ [] $ %{} 'TestEntry (:name |fixed-point)
            :code $ quote $ let
                factorial $ Y $ fn (recur-factorial)
                  fn (n)
                    if (< n 2) 1 $ * n $ recur-factorial (dec n)
              assert= 120 $ factorial 5
            :tags $ #{} :unit
        'apply-terms $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn apply-terms (head args)
            .fold args head $ fn (acc arg) (Term :app acc arg)
          :examples $ []
          :schema $ quote $ Fn Term (List Term) (-> Term)
        'b-fn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn b-fn (f)
            fn (g)
              fn (x)
                f $ g x
          :examples $ []
          :schema $ quote $ Fn
            Fn B $ -> C
            -> $ Fn
              Fn A $ -> B
              -> $ Fn A $ -> C
            :generics A B C
          :tests $ [] $ %{} 'TestEntry (:name |typed-b-composition)
            :code $ quote $ let
                inc1 $ fn (x) (+ x 1)
                dbl $ fn (x) (* x 2)
                bf $ b-fn inc1
                bfg $ bf dbl
              assert= 11 $ bfg 5
        'c-fn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn c-fn (f)
            fn (y)
              fn (x)
                let
                    fx $ f x
                  fx y
          :examples $ []
          :schema $ quote $ Fn
            Fn A $ -> $ Fn B (-> C)
            -> $ Fn B $ ->
              Fn A $ -> C
            :generics A B C
          :tests $ [] $ %{} 'TestEntry (:name |typed-c-flip)
            :code $ quote $ let
                sub $ fn (x)
                  fn (y) (- x y)
                cf $ c-fn sub
                cf3 $ cf 3
              assert= 7 $ cf3 10
        'display-name $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn display-name (x)
            cond
                &= x S
                , 'S
              (&= x I) 'I
              (&= x K) 'K
              (&= x B) 'B
              (&= x C) 'C
              (&= x W) 'W
              true x
          :examples $ []
          :schema $ quote $ Fn T (-> Dynamic) (:generics T) (:open :reflect)
        'format-term $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn format-term (term)
            match term
              (:var sym) (to-string sym)
              (:i) |I
              (:k) |K
              (:s) |S
              (:b) |B
              (:c) |C
              (:w) |W
              (:app f a)
                str "|(" (format-term f) "| " (format-term a) "|)"
          :examples $ []
          :schema $ quote $ Fn Term (-> String)
        'reduce-term $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reduce-term (term fuel)
            if (<= fuel 0) term $ match (step-term term)
              (:some next)
                recur next $ - fuel 1
              (:none) term
          :examples $ []
          :schema $ quote $ Fn Term Number (-> Term)
          :tests $ [] $ %{} 'TestEntry (:name |symbolic-combinator-laws)
            :code $ quote $ do
              let
                  vx $ Term :var 'x
                  vy $ Term :var 'y
                  vf $ Term :var 'f
                  vg $ Term :var 'g
                  skkx $ apply-terms (Term :s)
                    [] (Term :k) (Term :k) vx
                  bfgx $ apply-terms (Term :b) ([] vf vg vx)
                  cfyx $ apply-terms (Term :c) ([] vf vy vx)
                  wfx $ apply-terms (Term :w) ([] vf vx)
                  sfgx $ apply-terms (Term :s) ([] vf vg vx)
                assert= vx $ reduce-term skkx 16
                assert= "|(f (g x))" $ format-term $ reduce-term bfgx 16
                assert= "|((f x) y)" $ format-term $ reduce-term cfyx 16
                assert= "|((f x) x)" $ format-term $ reduce-term wfx 16
                assert= "|((f x) (g x))" $ format-term $ reduce-term sfgx 16
        's-fn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn s-fn (f)
            fn (g)
              fn (x)
                let
                    fx $ f x
                  fx $ g x
          :examples $ []
          :schema $ quote $ Fn
            Fn A $ -> $ Fn B (-> C)
            -> $ Fn
              Fn A $ -> B
              -> $ Fn A $ -> C
            :generics A B C
          :tests $ [] $ %{} 'TestEntry (:name |typed-s-laws)
            :code $ quote $ do
              let
                  add $ fn (x)
                    fn (y) (+ x y)
                  dbl $ fn (x) (* x 2)
                  s-add $ s-fn add
                  s-add-dbl $ s-add dbl
                  sk $ s-fn K
                  skk $ sk K
                assert= 15 $ s-add-dbl 5
                assert= 42 $ skk 42
        'step-term $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn step-term (term)
            match term
              (:app f a)
                let
                    reduced $ match f
                      (:i) (Some a)
                      (:app f1 x)
                        match f1
                          (:k) (Some x)
                          (:w)
                            Some $ Term :app (Term :app x a) a
                          (:app f2 g)
                            match f2
                              (:s)
                                Some $ Term :app (Term :app g a) (Term :app x a)
                              (:b)
                                Some $ Term :app g $ Term :app x a
                              (:c)
                                Some $ Term :app (Term :app g a) x
                              _ None
                          _ None
                      _ None
                  match reduced
                    (:some next) (Some next)
                    (:none)
                      match (step-term f)
                        (:some f')
                          Some $ Term :app f' a
                        (:none)
                          match (step-term a)
                            (:some a')
                              Some $ Term :app f a'
                            (:none) None
              _ None
          :examples $ []
          :schema $ quote $ Fn Term
            -> $ Option Term
        'w-fn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn w-fn (f)
            fn (x)
              let
                  fx $ f x
                fx x
          :examples $ []
          :schema $ quote $ Fn
            Fn A $ -> $ Fn A (-> B)
            -> $ Fn A $ -> B
            :generics A B
          :tests $ [] $ %{} 'TestEntry (:name |typed-w-duplicate)
            :code $ quote $ let
                add $ fn (x)
                  fn (y) (+ x y)
                wf $ w-fn add
              assert= 14 $ wf 7
        'y-fn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn y-fn (f)
            fn (x)
              let
                  step $ f $ y-fn f
                step x
          :examples $ []
          :schema $ quote $ Fn
            Fn
              Fn A $ -> B
              -> $ Fn A $ -> B
            -> $ Fn A $ -> B
            :generics A B
          :tests $ [] $ %{} 'TestEntry (:name |typed-y-factorial)
            :code $ quote $ let
                fact $ y-fn $ fn (self)
                  fn (n)
                    if (<= n 1) 1 $ * n $ self (- n 1)
              assert= 120 $ fact 5
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns combinators.core
    'combinators.main $ %{} 'FileEntry
      :defs $ {}
        'c-0 $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def c-0 I
          :examples $ []
          :schema $ quote $ Fn T (-> T) (:generics T)
        'c-and $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def c-and
            fn (x)
              fn (y) (Ap x y c-false)
          :examples $ []
          :schema $ quote $ Fn X
            -> $ Fn Y $ -> Dynamic
            :generics X Y
            :open :reflect
          :tests $ [] $ %{} 'TestEntry (:name |truth-table)
            :code $ quote $ do
              assert= :yes $ Ap c-and c-true c-true :yes :no
              assert= :no $ Ap c-and c-true c-false :yes :no
              assert= :no $ Ap c-and c-false c-true :yes :no
              assert= :no $ Ap c-and c-false c-false :yes :no
        'c-false $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def c-false
            fn (x)
              fn (y) y
          :examples $ []
          :schema $ quote $ Fn T
            -> $ Fn U $ -> U
            :generics T U
        'c-left $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def c-left
            fn (x) (Ap x c-true)
          :examples $ []
          :schema $ quote $ Fn X (-> Dynamic) (:generics X) (:open :reflect)
        'c-not $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def c-not
            fn (x) (Ap x c-false c-true)
          :examples $ []
          :schema $ quote $ Fn X (-> Dynamic) (:generics X) (:open :reflect)
        'c-or $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def c-or
            fn (x)
              fn (y) (Ap x c-true y)
          :examples $ []
          :schema $ quote $ Fn X
            -> $ Fn Y $ -> Dynamic
            :generics X Y
            :open :reflect
          :tests $ [] $ %{} 'TestEntry (:name |truth-table)
            :code $ quote $ do
              assert= :yes $ Ap c-or c-true c-true :yes :no
              assert= :yes $ Ap c-or c-true c-false :yes :no
              assert= :yes $ Ap c-or c-false c-true :yes :no
              assert= :no $ Ap c-or c-false c-false :yes :no
        'c-pair $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def c-pair
            fn (x)
              fn (y)
                fn (z) (Ap z x y)
          :examples $ []
          :schema $ quote $ Fn X
            -> $ Fn Y $ ->
              Fn Z $ -> Dynamic
            :generics X Y Z
            :open :reflect
        'c-right $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def c-right
            fn (x) (Ap x c-false)
          :examples $ []
          :schema $ quote $ Fn X (-> Dynamic) (:generics X) (:open :reflect)
          :tests $ [] $ %{} 'TestEntry (:name |pair-selection)
            :code $ quote $ assert= :right
              Ap c-right $ Ap c-pair :left :right
        'c-succ $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def c-succ
            fn (x) (Ap c-pair c-false x)
          :examples $ []
          :schema $ quote $ Fn X
            -> $ Fn Y $ -> Dynamic
            :generics X Y
            :open :reflect
          :tests $ [] $ %{} 'TestEntry (:name |preserves-predecessor)
            :code $ quote $ do
              assert= :first $ Ap c-right $ Ap c-succ :first
              assert= :second $ Ap c-right $ Ap c-succ :second
              assert= :no $ Ap c-left (Ap c-succ :first) :yes :no
              assert= :first $ Ap c-right $ Ap c-right
                Ap c-succ $ Ap c-succ :first
        'c-true $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def c-true
            fn (x)
              fn (y) x
          :examples $ []
          :schema $ quote $ Fn T
            -> $ Fn U $ -> T
            :generics T U
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (task!)
          :examples $ []
          :schema $ quote $ Fn (-> Unit)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (task!)
          :examples $ []
          :schema $ quote $ Fn (-> Unit)
        'task! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn task! ()
            dbg $ Ap I 'x
            dbg $ Ap S K K 'x
            dbg $ Ap W 'x 'y
            dbg $ Ap S K W K
            dbg $ Ap S K K W K
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:open :reflect)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns combinators.main
          :require $ combinators.core :refer $ S K I B C W Ap display-name

package main
import ("fmt"; "net/http"; "os"; "time")
func main() {
 if len(os.Args)!=2 { os.Exit(2) }
 c:=http.Client{Timeout: time.Second, CheckRedirect:func(_ *http.Request,_ []*http.Request) error {return http.ErrUseLastResponse}}
 r,e:=c.Get(os.Args[1]); if e!=nil {fmt.Fprintln(os.Stderr,"health request failed"); os.Exit(1)}
 r.Body.Close(); if r.StatusCode!=http.StatusOK {fmt.Fprintln(os.Stderr,"health status",r.StatusCode); os.Exit(1)}
}
